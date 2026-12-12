(() => {
  'use strict';

  const DB = 'onlyjump-save';
  const STORE = 'snapshots';
  const KEY = 'ascent';
  const LEGACY_FILE = '/userfs/app_userdata/OnlyJump/summit.cfg';
  const EMPTY = {current:'', previous:'', present:false};
  const validEnvelope = entry => entry && Number.isSafeInteger(entry.revision) && entry.revision>0
    && typeof entry.current==='string' && typeof entry.previous==='string';

  function openDatabase(name, version, upgrade) {
    return new Promise((resolve,reject) => {
      let settled=false;
      const finish=(error,value)=>{
        if(settled) return;
        settled=true;
        clearTimeout(timer);
        if(error) reject(error);
        else resolve(value);
      };
      // This bounds an unavailable boot. A timeout never acknowledges a save.
      const timer=setTimeout(()=>finish(Error('Storage open timed out')),3500);
      try {
        const request=version===undefined ? indexedDB.open(name) : indexedDB.open(name,version);
        let declinedUpgrade;
        request.onupgradeneeded=event=>{
          if(!settled && upgrade) upgrade(request.result);
          else {
            declinedUpgrade={oldVersion:event.oldVersion};
            request.transaction.abort();
          }
        };
        request.onsuccess=()=>{
          if(settled) request.result.close();
          else finish(null,request.result);
        };
        request.onerror=event=>{
          event.preventDefault();
          if(declinedUpgrade && !settled && request.error?.name==='AbortError') finish(null,declinedUpgrade);
          else finish(request.error || Error('Storage open failed'));
        };
        request.onblocked=()=>finish(Error('Storage open blocked'));
      } catch(error) { finish(error); }
    });
  }

  function readRow(db, store, key) {
    return new Promise((resolve,reject)=>{
      const tx=db.transaction(store,'readonly');
      const request=tx.objectStore(store).get(key);
      tx.oncomplete=()=>resolve(request.result);
      tx.onabort=()=>reject(tx.error || Error('Storage read aborted'));
    });
  }

  async function readLegacy() {
    // A declined upgrade reveals whether IDBFS already existed, without
    // changing its schema. Older databases may still contain the same store.
    let db=await openDatabase('/userfs',21);
    if('oldVersion' in db) {
      if(!db.oldVersion) return EMPTY;
      db=await openDatabase('/userfs');
    }
    if('oldVersion' in db) return EMPTY;
    try {
      if(!db.objectStoreNames.contains('FILE_DATA')) return EMPTY;
      const row=await readRow(db,'FILE_DATA',LEGACY_FILE);
      if(!row) return EMPTY;
      if(!(row.contents instanceof Uint8Array)) throw Error('Unreadable legacy save bytes');
      // Preserve invalid legacy data in place. A malformed UTF-8 payload is
      // never treated as an empty profile.
      return {current:new TextDecoder('utf-8',{fatal:true}).decode(row.contents),previous:'',present:true};
    } finally { db.close(); }
  }

  function writeRow(db, expected, text, sourceStatus, legacy) {
    return new Promise((resolve,reject)=>{
      let tx;
      try {
        tx=db.transaction(STORE,'readwrite',{durability:'strict'});
      } catch(error) {
        if(!(error instanceof TypeError)) throw error;
        tx=db.transaction(STORE,'readwrite');
      }
      const store=tx.objectStore(STORE);
      const read=store.get(KEY);
      let conflict=false;
      let failure;
      let next;
      tx.onabort=()=>reject(failure || tx.error || Error('Save transaction aborted'));
      tx.oncomplete=()=>resolve(conflict ? null : next);
      read.onsuccess=()=>{
        const row=read.result;
        if((row!==undefined && !validEnvelope(row)) || (row?.revision ?? 0)!==expected || expected>=Number.MAX_SAFE_INTEGER) {
          conflict=true;
          return;
        }
        try {
          let previous=row?.current ?? (sourceStatus==='valid' ? legacy : '');
          if(sourceStatus==='recovered' || sourceStatus==='corrupt') {
            if(row) store.put(row.current,'corrupt:'+row.revision);
            previous=row?.previous ?? '';
          }
          next={revision:expected+1,current:text,previous};
          store.put(next,KEY);
        } catch(error) {
          failure=error;
          tx.abort();
        }
      };
    });
  }

  window.openOnlyJumpSave=async (temporary, report) => {
    let db;
    let source=EMPTY;
    let revision=0;
    let acknowledged=null;
    let pending=null;
    let flight=null;
    let state='ready';
    let sourceStatus='missing';

    function publish(next) {
      if(next===state) return;
      state=next;
      report(state);
    }

    if(temporary) publish('temporary');
    else try {
      db=await openDatabase(DB,1,handle=>handle.createObjectStore(STORE));
      db.onversionchange=()=>db.close();
      const entry=await readRow(db,STORE,KEY);
      if(entry===undefined) source=await readLegacy();
      else {
        if(!validEnvelope(entry)) throw Error('Unsupported save envelope');
        revision=entry.revision;
        source={current:entry.current, previous:entry.previous, present:true};
      }
    } catch {
      db?.close();
      db=null;
      publish('unavailable');
    }

    async function drain() {
      while(pending!==null) {
        const text=pending;
        publish('pending');
        let result;
        try { result=await writeRow(db,revision,text,sourceStatus,source.current); }
        catch { publish('error'); return; }
        if(!result) { publish('conflict'); return; }
        revision=result.revision;
        sourceStatus='valid';
        acknowledged=text;
        if(pending===text) pending=null;
      }
      publish('saved');
    }

    function retry() {
      if(flight) return flight;
      if(!db || state==='conflict' || pending===null) return Promise.resolve();
      flight=drain().finally(()=>{flight=null;});
      return flight;
    }

    return {
      initial:()=>source,
      get state() { return state; },
      get canPersist() { return Boolean(db) && state!=='conflict'; },
      get dirty() { return pending!==null; },
      sourceLoaded(status) {
        sourceStatus=status;
        if(status==='unsupported') {
          db?.close();
          db=null;
          publish('unsupported');
        } else if(status==='corrupt' || status==='recovered') publish(status);
      },
      offer(text) {
        if(!db || state==='conflict') return;
        if(text===acknowledged && !flight) {
          pending=null;
          publish('saved');
          return;
        }
        pending=text;
        void retry();
      },
      retry,
      async settle() {
        // Recheck across the microtask boundary if another save was offered
        // while waiting for the previous flight to finish.
        do { await retry(); } while(db && pending!==null && state==='pending');
        return pending===null && state!=='conflict';
      },
    };
  };
})();
