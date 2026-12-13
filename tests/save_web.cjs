const { strict: assert } = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const { spawn } = require('node:child_process');
const { chromium, webkit } = require(process.env.PLAYWRIGHT_LIB || 'playwright');
const browserType = { chromium, webkit }[process.env.OJ_BROWSER || 'chromium'];
const base = new URL(process.argv[2]);
assert(['localhost', '127.0.0.1', '[::1]'].includes(base.hostname), 'Save tests require a disposable local origin');

const inspectSave = async (page, legacy = false) => page.evaluate(async old => {
  const request = req => new Promise((resolve,reject) => {
    req.onsuccess=()=>resolve(req.result);
    req.onerror=()=>reject(req.error);
  });
  const db=await request(indexedDB.open(old ? '/userfs' : 'onlyjump-save'));
  try {
    const tx=db.transaction(old ? 'FILE_DATA' : 'snapshots');
    const store=tx.objectStore(old ? 'FILE_DATA' : 'snapshots');
    if(!old) return await request(store.get('ascent'));
    const key=(await request(store.getAllKeys())).find(v=>v.endsWith('/OnlyJump/summit.cfg'));
    if(!key) return null;
    const row=await request(store.get(key));
    return {key,current:new TextDecoder().decode(row.contents)};
  } finally { db.close() }
},legacy);

const poll=async (probe, description)=>{
  const stop=Date.now()+16000;
  let result;
  while(Date.now()<stop) {
    result=await probe();
    if(result) return result;
    await new Promise(resolve=>setTimeout(resolve,120));
  }
  throw Error(description);
};

const ready = page => page.locator('#start[data-state=ready]').waitFor({timeout:45000});
const state = (page, value) => page.locator(`#saveStatus[data-save-state=${value}]`).waitFor({state:'attached',timeout:12000});
const legacyText = fs.readFileSync(path.join(__dirname,'fixtures/pre_collection.cfg'),'utf8');

async function seedLegacy(context, text=legacyText) {
  const tab=await context.newPage();
  await tab.goto(new URL('credits.txt',base).href);
  await tab.evaluate(text=>new Promise((resolve,reject)=>{
    const req=indexedDB.open('/userfs',21);
    req.onupgradeneeded=()=>req.result.createObjectStore('FILE_DATA').createIndex('timestamp','timestamp');
    req.onerror=()=>reject(req.error);
    req.onsuccess=()=>{
      const db=req.result;
      const tx=db.transaction('FILE_DATA','readwrite');
      const store=tx.objectStore('FILE_DATA');
      const timestamp=new Date();
      store.put({timestamp,mode:16895},'/userfs/app_userdata');
      store.put({timestamp,mode:16895},'/userfs/app_userdata/OnlyJump');
      store.put({timestamp,mode:33188,contents:new TextEncoder().encode(text)},'/userfs/app_userdata/OnlyJump/summit.cfg');
      tx.oncomplete=()=>{db.close();resolve()};
      tx.onabort=()=>reject(tx.error);
    };
  }),text);
  await tab.close();
}
async function open(context, address=base.href) {
  const page=await context.newPage();
  page.on('pageerror',error=>{page.qaErrors.push(error.message)});
  page.qaErrors=[];
  page.on('console',message=>{
    if(message.type()==='error' && /^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(message.text())) page.qaErrors.push(message.text());
  });
  await page.goto(address);
  try { await ready(page); }
  catch(error) { throw Error(`${await page.locator('#error').textContent()} | ${page.qaErrors.join(' | ')}`,{cause:error}); }
  return page;
}
async function drive(page,...args) {
  await page.evaluate(args=>window.qaDrive(...args),args);
}
function installProbe() {
  let ui;
  Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:bridge=>{
    ui=bridge;
    const bind=bridge.bindGame;
    bridge.bindGame=function(callback) {
      window.qaDrive=callback;
      return bind.call(this,callback);
    };
  }});
  const tx=IDBDatabase.prototype.transaction;
  IDBDatabase.prototype.transaction=function(...args) {
    if(this.name==='onlyjump-save' && args[1]==='readwrite' && window.qaFault==='before'){
      throw new DOMException('Injected storage permission','SecurityError');
    }
    const result=tx.apply(this,args);
    if(this.name==='onlyjump-save' && args[1]==='readwrite') {
      result.addEventListener('complete',()=>{
        window.qaAcks=(window.qaAcks||0)+1;
        window.qaDurability=result.durability || 'platform default';
      });
    }
    return result;
  };
  const put=IDBObjectStore.prototype.put;
  IDBObjectStore.prototype.put=function(value,key){
    const isSave=this.transaction.db.name==='onlyjump-save' && key==='ascent';
    if(isSave && window.qaFault==='write') throw new DOMException('Injected write failure','QuotaExceededError');
    const request=put.apply(this,arguments);
    if(isSave && window.qaFault==='commit') request.onsuccess=()=>this.transaction.abort();
    if(isSave && window.qaFault==='hold'){
      const keepOpen=()=>{
        window.qaHolding=true;
        if(window.qaFault==='hold') this.get('ascent').onsuccess=keepOpen;
      };
      request.onsuccess=keepOpen;
    }
    return request;
  };
}
async function newContext(browser) {
  const context=await browser.newContext({viewport:{width:800,height:540},hasTouch:true});
  await context.addInitScript(installProbe);
  return context;
}

async function stale(browser, legacy) {
  const context=await newContext(browser);
  try {
    if(!legacy) await seedLegacy(context);
    const a=await open(context);
    const b=await open(context);
    await a.bringToFront();
    if(!legacy) await drive(a,'start');
    await drive(a,'qa_find',0);
    const collected=await poll(async()=>{
      const snapshot=await inspectSave(a,legacy);
      return snapshot?.current?.includes('lost_property=1') && snapshot;
    },'winner never committed collectible');
    await drive(a,'qa_finish');
    if (!legacy) {
      await a.locator('body[data-mode=won]').waitFor();
      await state(a,'saved');
    }
    const winner=await poll(async()=>{
      const snapshot=await inspectSave(a,legacy);
      return snapshot?.current?.includes('fastest_ascent=') && !snapshot.current.includes('foothold=') && snapshot;
    },'winner did not commit complete official finish');
    if(!legacy){
      assert(winner.revision>collected.revision);
      const time=Number(winner.current.match(/24: (\d+)/)?.[1]);
      assert(time>0 && time<6000);
      assert.equal(Number(winner.current.match(/"ascent_cs": (\d+)/)?.[1]),time);
      assert.match(winner.current,/"jumps": 21/);
    }
    await b.bringToFront();
    await b.locator('#mute').click();
    if(!legacy) await state(b,'conflict');
    else await poll(async()=>{
      const row=await inspectSave(a,true);
      return row?.current?.includes('muted=true') && row;
    },'baseline second writer did not commit its settings-only change');
    const after=await inspectSave(a,legacy);
    if(!legacy) assert.deepEqual(after,winner);
    assert.equal(after.current,winner.current,'stale settings replaced the previous collectible/official snapshot');
    await a.close();
    await b.reload();
    await b.locator('#start[data-state=ready]').waitFor({timeout:90000});
    await b.locator('#mute').click();
    if(!legacy) {
      await b.locator('[data-save-state=saved]').waitFor();
      console.log('IndexedDB durability:',await b.evaluate(()=>window.qaDurability));
      const advanced=await inspectSave(b);
      assert.equal(advanced.revision,winner.revision+1);
      assert.match(advanced.current,/lost_property=1/);
      assert.match(advanced.current,/fastest_ascent=/);
      assert.doesNotMatch(advanced.current,/foothold=/);
      assert.match(advanced.current,/segment_ghost=/);
      assert.deepEqual([...a.qaErrors,...b.qaErrors],[]);
    }
    console.log('PASS Web stale writer and reload handover');
  } finally { await context.close(); }
}

async function recoveryAndModes(browser) {
  const context=await newContext(browser);
  try {
    await seedLegacy(context);
    const page=await open(context);
    await page.locator('#resumeAscent').waitFor();
    await page.locator('#openLostProperty').click();
    assert.equal(await page.locator('#lostPropertyItems [data-found]').count(),0);
    await page.locator('#closeLostProperty').click();
    await page.locator('#mute').click();
    await state(page,'saved');
    const migrated=await inspectSave(page);
    assert.equal(migrated.previous,legacyText);
    for(const value of ['best_height=13.7','fastest_ascent=','practice_unlocks=266304',
      'segment_ghost={','times={','character="dino"','route_ring=true','landing_guide=false',
      'art_style="oil"','foothold={','best_cs=7200','muted=false']){
      assert(migrated.current.includes(value),value);
    }
    assert.equal((await inspectSave(page,true)).current,legacyText);
    await page.locator('#resumeAscent').click();
    await drive(page,'qa_find',1);
    await poll(async()=>{
      const row=await inspectSave(page);
      return row.current.includes('lost_property=2') && row;
    },'resumed collectible was not durably saved');
    await state(page,'saved');
    const committed=await inspectSave(page);
    await page.reload();
    await ready(page);
    assert.deepEqual(await inspectSave(page),committed);
    await page.locator('#resumeAscent').click();
    await page.locator('#pause').click();
    await page.locator('#hintOptions summary').click();
    await page.evaluate(()=>window.qaFault='commit');
    await page.locator('#routeRing').click();
    await state(page,'error');
    const prior=await inspectSave(page);
    const dismissed=new Promise(resolve=>page.once('dialog',async dialog=>{await dialog.dismiss();resolve()}));
    await page.locator('#graphicsMode').click();
    await dismissed;
    assert.equal(new URL(page.url()).searchParams.has('lite'),false);
    assert.deepEqual(await inspectSave(page),prior);
    await page.evaluate(()=>window.qaFault='');
    await Promise.all([
      page.waitForURL(url=>url.searchParams.get('lite')==='1'),
      page.locator('#graphicsMode').click(),
    ]);
    await ready(page);
    assert.match((await inspectSave(page)).current,/lost_property=2/);
    assert.match((await inspectSave(page)).current,/route_ring=false/);
    await page.close();
    const reopened=await open(context,new URL('?lite=1',base).href);
    assert.match((await inspectSave(reopened)).current,/lost_property=2/);
    const preTemporary=await inspectSave(reopened);
    const temporary=await open(context,new URL('?temporary=1&lite=1',base).href);
    await state(temporary,'temporary');
    await temporary.locator('#mute').click();
    await drive(temporary,'qa_find',2);
    await drive(temporary,'pause');
    await temporary.locator('#buttonSizes input[value=compact]').check();
    assert.equal(await temporary.evaluate(()=>localStorage.getItem('onlyjump.buttonSize')),null);
    await temporary.close();
    assert.deepEqual(await inspectSave(reopened),preTemporary);
    assert.deepEqual([...page.qaErrors,...reopened.qaErrors],[]);
    console.log('PASS Web legacy migration, resumed collection, immediate reload, graphics reload, close/reopen and isolated temporary mode');
  } finally { await context.close(); }
}

async function faultCases(browser) {
  const context=await newContext(browser);
  try {
    const page=await open(context);
    await page.locator('#mute').click();
    await state(page,'saved');
    const initial=await inspectSave(page);
    for(const fault of ['before','write','commit']){
      await page.evaluate(fault=>window.qaFault=fault,fault);
      const before=await inspectSave(page);
      const acks=await page.evaluate(()=>window.qaAcks);
      await page.locator('#mute').click();
      await state(page,'error');
      assert.deepEqual(await inspectSave(page),before,`last valid save after ${fault}`);
      assert.equal(await page.evaluate(()=>window.qaAcks),acks,`no completion event after ${fault}`);
      await page.evaluate(()=>{
        window.qaFault='';
        document.dispatchEvent(new Event('visibilitychange'));
      });
      await state(page,'saved');
      const retried=await inspectSave(page);
      assert.equal(retried.revision,before.revision+1);
      assert.notEqual(retried.current,before.current);
    }
    assert.equal((await inspectSave(page)).revision,initial.revision+3);
    await page.evaluate(()=>window.qaFault='commit');
    await page.locator('#mute').click();
    await state(page,'error');
    const durable=await inspectSave(page);
    await page.reload();
    await ready(page);
    assert.deepEqual(await inspectSave(page),durable,'reload after failed commit keeps last acknowledged state');
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS Web permission, request failure, aborted commit, retry and pending-loss detection');
  } finally { await context.close(); }

  const blocked=await newContext(browser);
  try {
    await blocked.addInitScript(()=>{
      const open=IDBFactory.prototype.open;
      IDBFactory.prototype.open=function(name,...args){
        if(name==='onlyjump-save') throw new DOMException('Injected storage unavailable','SecurityError');
        return open.call(this,name,...args);
      };
    });
    const page=await open(blocked);
    await state(page,'unavailable');
    await page.locator('#start').click();
    await page.locator('#mute').click();
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS Web unavailable storage does not block gameplay');
  } finally { await blocked.close(); }
}

async function injectEnvelope(page, data) {
  await page.evaluate(data=>new Promise((resolve,reject)=>{
    const req=indexedDB.open('onlyjump-save');
    req.onerror=()=>reject(req.error);
    req.onsuccess=()=>{
      const db=req.result;
      const tx=db.transaction('snapshots','readwrite');
      tx.objectStore('snapshots').put(data,'ascent');
      tx.oncomplete=()=>{db.close();resolve()};
      tx.onabort=()=>reject(tx.error);
    };
  }),data);
}

async function incompatibleAndCorrupt(browser) {
  const context=await newContext(browser);
  try {
    const source=await open(context);
    const invalid='[run]\nbest_height=(\n';
    await injectEnvelope(source,{revision:1,current:invalid,previous:legacyText});
    await source.close();
    const recovered=await open(context);
    await state(recovered,'recovered');
    assert.equal((await inspectSave(recovered)).current,invalid);
    await recovered.locator('#resumeAscent').waitFor();
    await recovered.locator('#mute').click();
    await state(recovered,'saved');
    const fixed=await inspectSave(recovered);
    assert.equal(fixed.previous,legacyText);
    assert.match(fixed.current,/best_height=13.7/);
    const archived=await recovered.evaluate(()=>new Promise((resolve,reject)=>{
      const req=indexedDB.open('onlyjump-save');
      req.onerror=()=>reject(req.error);
      req.onsuccess=()=>{
        const db=req.result;
        const read=db.transaction('snapshots').objectStore('snapshots').get('corrupt:1');
        read.onsuccess=()=>{db.close();resolve(read.result)};
        read.onerror=()=>reject(read.error);
      };
    }));
    assert.equal(archived,invalid);
    assert.deepEqual(recovered.qaErrors.filter(x=>!x.startsWith('ERROR: ConfigFile parse error at <string>:1: Expected value,')),[]);
    const future={revision:3,current:'[save]\nversion=99\n'+legacyText,previous:fixed.current};
    await injectEnvelope(recovered,future);
    await recovered.close();
    const readonly=await open(context);
    await state(readonly,'unsupported');
    await readonly.locator('#mute').click();
    assert.deepEqual(await inspectSave(readonly),future);
    assert.deepEqual(readonly.qaErrors,[]);
    console.log('PASS Web corrupt source archival, previous recovery, and future schema protection');
  } finally { await context.close(); }
}

async function processRestart() {
  const profile=process.env.OJ_PROFILE;
  assert(profile && path.isAbsolute(profile) && !fs.existsSync(profile),'Use a new disposable Ext profile');
  let chrome;
  let browser;
  async function launch() {
    const executable=process.env.OJ_BROWSER_BIN || chromium.executablePath();
    chrome=spawn(executable,['--headless=new','--no-first-run','--remote-debugging-port=0',`--user-data-dir=${profile}`],{stdio:'ignore'});
    const portFile=path.join(profile,'DevToolsActivePort');
    const port=await poll(()=>fs.existsSync(portFile) && fs.readFileSync(portFile,'utf8').split('\n')[0],'Chrome debugging port did not open');
    browser=await chromium.connectOverCDP('http://127.0.0.1:'+port);
    const context=browser.contexts()[0];
    await context.addInitScript(installProbe);
    return context;
  }
  async function killChrome() {
    const exited=new Promise(resolve=>chrome.once('exit',resolve));
    assert(chrome.kill('SIGKILL'));
    await exited;
    const portFile=path.join(profile,'DevToolsActivePort');
    if(fs.existsSync(portFile)) fs.unlinkSync(portFile);
    chrome=null;
  }
  try {
    const context=await launch();
    const page=await open(context);
    await drive(page,'qa_find',0);
    const saved=await poll(async()=>{
      const row=await inspectSave(page);
      return row?.current.includes('lost_property=1') && row;
    },'browser process did not acknowledge collection');
    await state(page,'saved');
    await drive(page,'qa_finish');
    await page.locator('body[data-mode=won]').waitFor();
    await state(page,'saved');
    const finished=await inspectSave(page);
    assert.match(finished.current,/fastest_ascent=/);
    assert.match(finished.current,/lost_property=1/);
    assert(finished.revision>saved.revision);
    await page.evaluate(()=>window.qaFault='hold');
    await drive(page,'mute');
    await state(page,'pending');
    await page.waitForFunction(()=>window.qaHolding);
    await killChrome();
    const reopened=await open(await launch());
    assert.deepEqual(await inspectSave(reopened),finished);
    console.log('PASS Chromium SIGKILL/reopen preserves acknowledged collection and record, excludes in-flight update');
  } finally {
    if(chrome) await killChrome();
  }
}

async function preferenceConflict(browser) {
  const context=await newContext(browser);
  try {
    const first=await open(context);
    const second=await open(context);
    await second.locator('#start').click();
    await second.locator('#pause').click();
    await first.bringToFront();
    await first.locator('#mute').click();
    await state(first,'saved');
    const winner=await inspectSave(first);
    await second.bringToFront();
    await second.locator('#buttonSizes input[value=compact]').check();
    assert.equal(await first.evaluate(()=>localStorage.getItem('onlyjump.buttonSize')),null,'stale tab must not write standalone size preference');
    await state(second,'conflict');
    assert.deepEqual(await inspectSave(first),winner);
    await second.close();
    await first.bringToFront();
    await first.locator('#start').click();
    await first.locator('#pause').click();
    await first.locator('#buttonSizes input[value=large]').check();
    await poll(async()=>(await inspectSave(first)).revision>winner.revision,'size edit not committed');
    await first.reload();
    await ready(first);
    assert.equal(await first.locator('body').getAttribute('data-button-size'),'large');
    assert.deepEqual(first.qaErrors,[]);
    console.log('PASS Web size preference rejects stale edit and survives owner reload');
  } finally { await context.close(); }
}

async function resumeFirst(browser) {
  const context=await newContext(browser);
  try {
    await seedLegacy(context);
    const page=await open(context);
    assert.match(await page.locator('#start').innerText(),/繼續.*錄音帶[\s\S]*4\.7\s*m/s);
    await page.locator('#newAscent').click();
    assert.match(await page.locator('#abandon').innerText(),/失物.*紀錄/);
    await page.locator('#keepProgress').click();
    assert.equal(await inspectSave(page),undefined);
    await page.reload();
    await ready(page);
    await page.locator('#start').click();
    await page.locator('body[data-mode=playing]').waitFor();
    assert.equal(await page.locator('#ledge').textContent(),'6 / 24');
    await page.locator('#pause').click();
    await page.locator('#reset').click();
    await page.locator('#keepProgress').click();
    assert.equal(await page.locator('body').getAttribute('data-mode'),'paused');
    await page.locator('#menu').click();
    await page.locator('#newAscent').click();
    await page.locator('#confirmNew').click();
    await page.locator('body[data-mode=playing]').waitFor();
    await state(page,'saved');
    assert.doesNotMatch((await inspectSave(page)).current,/foothold=/);
    await page.reload();
    await ready(page);
    assert.equal(await page.locator('#newAscent').isVisible(),false);
    assert.equal(await page.locator('#start-label').textContent(),'開始攀登');
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS resume first, cancel and reload, pause confirmation and intentional abandonment');
  } finally { await context.close(); }
}

async function damagedSnapshots(browser) {
  const context=await newContext(browser);
  try {
    const page=await open(context);
    const full='[save]\nversion=1\n'+legacyText+'\n[discovery]\nlost_property=7\n';
    const partial='[save]\nversion=1\n[run]\nbest_height=13.7\n';
    await injectEnvelope(page,{revision:17,current:partial,previous:full});
    await page.reload();
    await ready(page);
    await state(page,'recovered');
    await page.locator('#mute').click();
    await state(page,'saved');
    const recovered=await inspectSave(page);
    assert.equal(recovered.revision,18);
    assert.equal(recovered.previous,full);
    assert.match(recovered.current,/lost_property=7/);
    assert.match(recovered.current,/sha256="[0-9a-f]{64}"/);
    assert.match(recovered.current,/foothold=/);
    for(const current of ['[save]\nversion=99\n[run]\nbest_height=(\n','[save]\nversion=(\n']){
      const future={revision:19,current,previous:full};
      await injectEnvelope(page,future);
      await page.reload();
      await ready(page);
      await state(page,'unsupported');
      await page.locator('#mute').click();
      assert.deepEqual(await inspectSave(page),future);
    }
    for(const bad of [legacyText.replace('4.68','8.68'),legacyText.replace('ability": ""','ability": "double"').replace('charges": 0','charges": 3').replace('seconds": 0.0','seconds": 15.0')]){
      await injectEnvelope(page,{revision:20,current:bad,previous:full});
      await page.reload();
      await ready(page);
      assert.equal(await page.locator('#resumeAscent').isVisible(),false);
      await page.locator('#mute').click();
      await state(page,'saved');
      const clean=await inspectSave(page);
      assert.match(clean.current,/best_cs=7200/);
      assert.doesNotMatch(clean.current,/foothold=/);
    }
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS Web partial save recovery, future bad tails, invalid support and unearned powers');
  } finally { await context.close(); }
}

async function coaching(browser) {
  const context=await newContext(browser);
  try{
    const page=await open(context);
    await page.locator('#start').click();
    const coach=page.locator('#coach');
    assert.equal(await coach.isVisible(),true,'first jump should offer a skippable tip');
    assert.match(await coach.innerText(),/向前.*跳/);
    for(const [id,caption] of [[1,/對準/],[2,/加速.*跳/],[3,null]]){
      await drive(page,'qa_land',id);
      await page.waitForFunction(id=>document.querySelector('#ledge').textContent===id+' / 24',id);
      if(caption)assert.match(await coach.innerText(),caption);
      else assert.equal(await coach.isVisible(),false);
    }
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS jump lessons advance on landing and end after three stops');
  }finally{await context.close()}
}

async function practiceReview(browser) {
  const context=await newContext(browser);
  try {
    await seedLegacy(context);
    const page=await open(context);
    await page.locator('#practiceMenu').click();
    await page.locator('#practiceChoices [data-stop="6"]').click();
    await drive(page,'sprint',true);
    await drive(page,'stick',0,1);
    await page.waitForFunction(()=>document.querySelector('#ledge').textContent==='6 / 12');
    await page.waitForTimeout(180);
    await drive(page,'jump');
    await page.locator('#reviewJump').waitFor({timeout:9000});
    await drive(page,'stick',0,0);
    await page.locator('#reviewJump').click();
    await page.locator('#reviewPanel[open]').waitFor();
    assert.equal(await page.locator('body').getAttribute('data-mode'),'paused');
    assert.match(await page.locator('#reviewText').innerText(),/方向相反/);
    await page.locator('#playReview').click();
    await page.waitForFunction(()=>document.querySelector('#reviewMap').dataset.frame>2);
    await page.locator('#closeReview').click();
    await page.locator('body[data-mode=playing]').waitFor();
    await page.locator('#pause').click();
    await page.locator('#reset').click();
    assert.equal(await page.locator('#reviewJump').isVisible(),false);
    assert.equal(await inspectSave(page),undefined,'practice review cannot touch permanent progress');
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS optional practice review, playback, retry and save isolation');
  } finally { await context.close(); }
}

async function practiceRoutes(browser) {
  const context=await newContext(browser);
  try {
    await seedLegacy(context,legacyText.replace('segment_ghost=false','segment_ghost=true'));
    const page=await open(context);
    const section=page.locator('#practiceChoices [data-stop="6"]');
    const choose=async key=>page.locator('#shadowChoice label').filter({hasText:key}).click();
    await page.setViewportSize({width:844,height:390});
    await page.locator('#practiceMenu').click();
    assert.equal(await section.getAttribute('data-replay'),'正式片段');
    await choose('零跌影子');
    assert.equal(await section.getAttribute('data-replay'),'未有影子');
    await section.click();
    await page.locator('body[data-mode=playing]').waitFor();
    await page.locator('#branch').click();
    await page.locator('#notice').filter({hasText:'跳過兩站'}).waitFor({timeout:5000});
    assert.match(await page.locator('#notice').innerText(),/紅段.*電子琴/);
    await page.locator('#branch').click();
    await page.locator('#pause').click();
    await page.locator('#hintOptions summary').click();
    for (const selector of ['#rescueHints','#manualGrip']) {
      assert(await page.locator(selector).isChecked());
      await page.locator(selector).uncheck();
    }
    await state(page,'saved');
    await page.locator('#continue').click();
    await drive(page,'qa_land',9);
    await page.waitForFunction(()=>document.querySelector('#ledge').textContent==='9 / 12');
    await drive(page,'qa_land',12);
    await page.locator('body[data-mode=won]').waitFor({timeout:6000});
    await state(page,'saved');
    const saved=await inspectSave(page);
    for (const word of ['ghosts={','"clean": {','"fastest": {','manual_grip=false','rescue_hints=false',
        'segment_ghost={','"ascent_cs": 6500','foothold={','best_cs=7200','practice_unlocks=266304']) {
      assert(saved.current.includes(word),word);
    }
    await page.reload();
    await ready(page);
    await page.setViewportSize({width:390,height:844});
    await page.locator('#practiceMenu').click();
    for(const key of ['最快影子','零跌影子']){
      await choose(key);
      assert.equal(await section.getAttribute('data-replay'),'可追趕');
      assert.equal(await page.locator('#practiceChoices [data-stop="18"]').getAttribute('data-replay'),'未有影子');
    }
    await section.click();
    await drive(page,'qa_land',9);
    await page.locator('#split').filter({hasText:'零跌影子'}).waitFor({timeout:6000});
    await page.locator('#pause').click();
    await page.locator('#hintOptions summary').click();
    assert(!await page.locator('#rescueHints').isChecked());
    assert(!await page.locator('#manualGrip').isChecked());
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS branch, options, practice traces, shared landing delta and durable reload');
  } finally { await context.close(); }
}

async function practiceRescues(browser) {
  const context=await newContext(browser);
  try {
    await seedLegacy(context,legacyText.replace('art_style="oil"','art_style="normal"'));
    const page=await open(context);
    await page.setViewportSize({width:844,height:390});
    await page.locator('#practiceMenu').click();
    await page.locator('#practiceChoices [data-stop="18"]').click();
    await page.waitForFunction(()=>document.querySelector('#ledge').textContent==='18 / 24');
    await drive(page,'qa_sheet');
    await page.waitForFunction(()=>document.querySelector('#ledge').textContent==='20 / 24',null,{timeout:5000});
    // Drive stick and jump against the simulation clock, including slow frames.
    await page.evaluate(()=>{
      const ui=window.OnlyJumpUI, update=ui.update;
      let start, step=0;
      window.events=[];
      ui.update=function(...args){
        const result=update.apply(ui,args);
        start??=args[6];
        const dt=args[6]-start;
        const hand=document.querySelector('#handCue');
        const notice=document.querySelector('#notice');
        if(!notice.hidden && window.events.at(-1)!==notice.textContent)window.events.push(notice.textContent);
        if(step===0 && dt>=.1){step++;queueMicrotask(()=>window.qaDrive('stick',.15,0))}
        else if(step===1 && dt>=.16){step++;queueMicrotask(()=>window.qaDrive('stick',0,0))}
        else if(step===2 && dt>=.45){step++;queueMicrotask(()=>window.qaDrive('jump'))}
        else if(step===3 && !hand.hidden){
          step++;
          window.handPrompt=hand.innerText;
          queueMicrotask(()=>window.qaDrive('stick',1,0));
        }else if(step===4 && hand.hidden){step++;queueMicrotask(()=>window.qaDrive('stick',0,0))}
        return result;
      };
    });
    await page.waitForFunction(()=>window.handPrompt,null,{timeout:8000});
    assert.match(await page.evaluate(()=>window.handPrompt),/✋.*→.*捉實/);
    await page.waitForFunction(()=>document.querySelector('#ledge').textContent==='22 / 24',null,{timeout:6000});
    await drive(page,'qa_drop');
    await page.waitForFunction(()=>window.events.some(x=>x.includes('接返主線') && x.includes('電纜轆')),null,{timeout:6000});
    assert((await page.evaluate(()=>window.events)).some(x=>x.includes('落點') && x.includes('吊貨網')));
    assert(await page.evaluate(()=>{
      const pad=document.querySelector('#pad').getBoundingClientRect();
      return ['#notice','#reviewJump'].every(selector=>{
        const rect=document.querySelector(selector).getBoundingClientRect();
        return rect.bottom<=pad.top || rect.left>=pad.right;
      });
    }),'return directions and replay cannot cover the thumb pad');
    assert.equal(await inspectSave(page),undefined,'grip and rescue practice leave the permanent save untouched');
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS manual hand cue, directional pull, confirmed net forecast and return arrow');
  } finally { await context.close(); }
}

async function checkTargetLabel(page) {
  await page.evaluate(()=>{
    const ui=window.OnlyJumpUI;
    const hint=ui.pickupHint;
    window.clearTarget=[];
    ui.pickupHint=function(...args){
      const result=hint.apply(this,args);
      const tag=document.getElementById('pickupHint');
      const [l,t,r,b]=args.slice(15);
      if(!tag.hidden && args[2].includes('飛爪') && r>l && b>t && l>0 && r<1 && t>0 && b<1){
        const box=tag.getBoundingClientRect();
        window.clearTarget.push(box.right<=l*innerWidth || box.left>=r*innerWidth ||
          box.bottom<=t*innerHeight || box.top>=b*innerHeight);
      }
      return result;
    };
  });
  await page.locator('#align').tap();
  await page.waitForFunction(()=>window.clearTarget.length>=4,null,{timeout:5000});
  assert((await page.evaluate(()=>window.clearTarget)).every(Boolean),'hook label covers the suitcase target');
}

async function precisionChallenge(browser) {
  const context=await newContext(browser);
  try {
    await seedLegacy(context);
    const page=await open(context);
    await page.setViewportSize({width:844,height:390});
    await page.locator('#resumeAscent').waitFor();
    await page.locator('#mute').tap();
    await state(page,'saved');
    const before=await inspectSave(page);
    assert(before.current.includes('foothold={'));
    await page.locator('#openLostProperty').tap();
    await page.locator('#startPrecision').tap();
    await page.locator('#sectionName').filter({hasText:'五跳挑戰'}).waitFor({timeout:6000});
    assert.equal(await page.locator('#precisionScore').innerText(),'0');
    for(let id=2;id<=6;id++){
      await drive(page,'qa_land',id);
      const row=id===6?'finalMarks':'scoreMarks';
      await page.locator('#'+row+' b:nth-child('+(id-1)+')[data-points="100"]').waitFor({timeout:6000});
      assert.equal(await page.locator('#precisionScore').textContent(),String((id-1)*100));
      if(id===3){
        await checkTargetLabel(page);
        await page.locator('#pause').tap();
        await page.locator('#pauseLostProperty').tap();
        assert(await page.locator('#startPrecision').isHidden());
        await page.locator('#closeLostProperty').tap();
        await page.locator('#continue').tap();
        await drive(page,'qa_land',2);
        await page.locator('#nextProp').filter({hasText:'膽機電視'}).waitFor({timeout:6000});
        assert.equal(await page.locator('#precisionScore').innerText(),'200');
      }
    }
    assert.match(await page.locator('#timing').innerText(),/五連正中.*500 \/ 500/);
    assert.equal(await page.locator('#finalMarks [data-points="100"]').count(),5);
    await page.locator('#continue').tap();
    await page.locator('#scoreTicket').waitFor({timeout:6000});
    assert.equal(await page.locator('#scoreMarks [data-points]').count(),0);
    await drive(page,'qa_land',6);
    await page.locator('body[data-mode=won]').waitFor({timeout:6000});
    assert.equal(await page.locator('#finalMarks [data-points="0"]').count(),4);
    assert.match(await page.locator('#timing').innerText(),/100 \/ 500[^]*本次最高 500/);
    await page.locator('#menu').tap();
    await page.locator('#resumeAscent').waitFor({timeout:6000});
    assert.deepEqual(await inspectSave(page),before);
    await page.reload();
    await ready(page);
    await page.locator('#start').tap();
    await page.locator('#sectionName').filter({hasText:'續玩攀登'}).waitFor({timeout:6000});
    assert(await page.locator('#scoreTicket').isHidden());
    assert(await page.locator('#height').isVisible());
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS five-jump scorecard, pause, repeat landing, session best, clean retry and untouched bookmark');
  } finally { await context.close(); }
}

async function friendChallenge(browser) {
  const host=await newContext(browser);
  const guest=await newContext(browser);
  try{
    // Test the payload and denial paths without ever sending or copying externally.
    await host.addInitScript(()=>{
      Object.defineProperty(navigator,'share',{value:async data=>{
        window.qaShare=data;
        throw new DOMException('Cancelled','AbortError');
      }});
      Object.defineProperty(navigator,'clipboard',{value:{writeText:async text=>{
        if(window.denyCopy)throw new DOMException('Denied','NotAllowedError');
        window.qaCopy=text;
      }}});
    });
    const a=await open(host,base.href+'?temporary=1&lite=1#five=1-33333-1');
    await a.locator('#acceptFive').tap();
    await a.locator('#rivalMarks').waitFor();
    await drive(a,'qa_land',3);
    await a.locator('#sectionName').filter({hasText:'你落後 100 分'}).waitFor({timeout:6000});
    await drive(a,'qa_land',6);
    await a.locator('#shareFive').tap();
    const link=await a.locator('#fiveURL').inputValue();
    const target=new URL(link);
    assert.equal(target.origin+target.pathname,base.origin+base.pathname);
    assert.equal(target.search,'');
    assert.match(target.hash,/^#five=1-03003-[1-9][0-9]*$/);
    assert.equal(await a.locator('#duelLead').textContent(),'差 300 分');
    await a.locator('#nativeFive').tap();
    await a.locator('#copyFive').tap();
    assert.equal(await a.evaluate(()=>window.qaShare.url),link);
    assert.equal(await a.evaluate(()=>window.qaCopy),link);
    await a.evaluate(()=>window.denyCopy=true);
    await a.locator('#copyFive').tap();
    await a.locator('#shareStatus').filter({hasText:'長按'}).waitFor();
    assert.equal(await a.locator('#fiveURL').evaluate(el=>el.selectionEnd-el.selectionStart),link.length);
    assert.deepEqual(a.qaErrors,[]);
    await a.close();

    await seedLegacy(guest);
    const b=await open(guest,link);
    await b.locator('#fiveCard').waitFor();
    assert.equal(await b.locator('#cardPoints').innerText(),'200');
    await b.locator('#closeFive').tap();
    await b.locator('#resumeAscent').waitFor();
    await b.locator('#mute').tap();
    await state(b,'saved');
    const before=await inspectSave(b);
    assert(before.current.includes('foothold={'));
    await b.locator('#openLostProperty').tap();
    await b.locator('#startPrecision').tap();
    await b.locator('#acceptFive').tap();
    await drive(b,'qa_land',2);
    await b.locator('#sectionName').filter({hasText:'你領先 100 分'}).waitFor({timeout:6000});
    await drive(b,'qa_land',3);
    await b.locator('#scoreMarks b:nth-child(2)[data-points="100"]').waitFor();
    await drive(b,'qa_land',6);
    await b.locator('#duelLead').filter({hasText:'贏咗 100 分'}).waitFor();
    await b.locator('#shareFive').tap();
    assert.match(await b.locator('#fiveURL').inputValue(),/#five=1-33003-[1-9][0-9]*$/);
    await b.locator('#closeFive').tap();
    await b.locator('#landingLab').waitFor({timeout:5000});
    assert.match(await b.locator('#aimStop').innerText(),/皮喼/);
    assert(await b.locator('#newFoot').isHidden());
    for(const [width,height] of [[320,480],[390,844],[640,280],[568,320],[768,1024],[844,390]]){
      await b.setViewportSize({width,height});
      const fits=await b.evaluate(async()=>{
        await document.fonts.ready;
        await new Promise(requestAnimationFrame);
        const panel=document.querySelector('#overlay .panel');
        return panel.scrollWidth<=panel.clientWidth+1 && ['#menu','#continue','#trainJump','#shareFive'].every(id=>{
          const rect=document.querySelector(id).getBoundingClientRect();
          return rect.height>0 && rect.top>=0 && rect.bottom<=innerHeight && rect.left>=0 && rect.right<=innerWidth;
        });
      });
      assert(fits,width+'x'+height+' result and training controls');
    }
    await b.locator('#trainJump').tap();
    await b.locator('#sectionName').filter({hasText:'單跳特訓 · 第 3 跳'}).waitFor({timeout:6000});
    assert(await b.locator('#rivalMarks').isHidden());
    await drive(b,'qa_land',4);
    await b.locator('#report').filter({hasText:'成功落到目標'}).waitFor({timeout:6000});
    assert(await b.locator('#shareFive').isHidden() && await b.locator('#duelResult').isHidden());
    assert.equal(await b.locator('#finalMarks [data-points="0"]').count(),2);
    await b.locator('#finalMarks button').nth(1).tap();
    await b.locator('#trainJump').tap();
    await b.locator('#pause').tap();
    await b.locator('#reset').tap();
    await b.locator('#sectionName').filter({hasText:'第 2 跳'}).waitFor({timeout:6000});
    await drive(b,'qa_land',3);
    await b.locator('#oldFoot').waitFor({timeout:6000});
    assert.match(await b.locator('#timing').innerText(),/100 \/ 100/);
    assert.deepEqual(await inspectSave(b),before);
    console.log('PASS six landing charts, skipped station, single jumps, comparison, unchanged original card and bookmark');
    await b.locator('#continue').tap();
    await b.locator('#rivalMarks').waitFor();
    assert.equal(await b.locator('#precisionScore').innerText(),'0');
    assert.equal(await b.locator('#rivalMarks [data-next]').count(),1);
    await b.locator('#pause').tap();
    await b.locator('#menu').tap();
    await b.locator('#resumeAscent').waitFor();
    assert.deepEqual(await inspectSave(b),before);
    await b.locator('#start').tap();
    await b.locator('#sectionName').filter({hasText:'續玩攀登'}).waitFor({timeout:6000});
    assert.deepEqual(b.qaErrors,[]);
    console.log('PASS two isolated players, per-stop lead, counterchallenge, share cancellation, denied clipboard and preserved climb');
  }finally{await host.close();await guest.close();}
}

async function weeklyAndQuality(browser) {
  const context=await newContext(browser);
  try{
    await seedLegacy(context,legacyText.replace('[controls]','[discovery]\nlost_property=7\n\n[controls]'));
    const page=await open(context);
    await page.setViewportSize({width:844,height:390});
    const book=page.locator('#openLostProperty');
    await book.click();
    assert.equal(await page.locator('#lostPropertyItems [data-found]').count(),3);
    const job=await page.locator('#jobRoute').innerText();
    const destination={'錄音帶':6,'失物招領枱':18,'天台太陽傘':24}[job.split(' → ')[1]];
    assert(destination,'weekly route names a playable destination');
    await page.locator('#startJob').click();
    await page.locator('#sectionName').filter({hasText:'委託'}).waitFor({timeout:6000});
    await page.locator('#pause').click();
    await page.locator('#hintOptions summary').click();
    const initial=await page.locator('#canvas').evaluate(c=>c.width);
    await page.locator('#quality').selectOption('economy');
    await page.waitForFunction(width=>document.querySelector('#canvas').width<width*.8,initial,{timeout:6000});
    await page.locator('#continue').click();
    await drive(page,'qa_land',destination);
    await page.locator('body[data-mode=won]').waitFor({timeout:7000});
    assert.match(await page.locator('#timing').innerText(),/新貼紙/);
    await state(page,'saved');
    const save=await inspectSave(page);
    for(const key of ['[weekly]','quality="economy"','lost_property=7','foothold={','best_cs=7200','"ascent_cs": 6500','"fastest": 2100'])assert(save.current.includes(key),key);
    await page.reload();
    await ready(page);
    await book.click();
    await page.locator('#stamps [data-current][data-earned]').waitFor({timeout:5000});
    assert.match(await page.locator('#jobRecord').innerText(),/最快/);
    await page.locator('#startJob').click();
    await page.locator('#pause').click();
    await page.locator('#hintOptions summary').click();
    assert.equal(await page.locator('#quality').inputValue(),'economy');
    await page.locator('#quality').selectOption('full');
    await page.waitForFunction(width=>document.querySelector('#canvas').width===width,initial,{timeout:6000});
    assert.deepEqual(page.qaErrors,[]);
    console.log('PASS weekly job with full collection, isolated stamps, quality lock and reopen');
  } finally { await context.close(); }
}

async function main() {
  const browser=await browserType.launch({executablePath:process.env.OJ_BROWSER_BIN});
  try {
    console.log('Browser',browserType.name(),browser.version());
    await stale(browser,process.argv[3]==='baseline');
    if(process.argv[3]!=='baseline'){
      await preferenceConflict(browser);
      await damagedSnapshots(browser);
      await resumeFirst(browser);
      await coaching(browser);
      await practiceReview(browser);
      await practiceRoutes(browser);
      await practiceRescues(browser);
      await weeklyAndQuality(browser);
      await precisionChallenge(browser);
      await friendChallenge(browser);
      await recoveryAndModes(browser);
      await faultCases(browser);
      await incompatibleAndCorrupt(browser);
    }
  } finally { await browser.close(); }
  if(process.env.OJ_PROFILE) await processRestart();
}
main().catch(error=>{console.error(error); process.exitCode=1});
