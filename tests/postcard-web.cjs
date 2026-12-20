// Run against a disposable, loopback-only tests/save_web_fixture.gd export.
// Only the initial placement is synthetic. Jump via the actual touch controls.
const assert=require('node:assert/strict'),fs=require('node:fs');
const pw=require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url=new URL(process.argv[2]),dir=process.env.OJ_SCREENSHOTS;
assert(['127.0.0.1','localhost','[::1]'].includes(url.hostname));
const kind=process.env.OJ_BROWSER || 'webkit';
if(dir)fs.mkdirSync(dir,{recursive:true});

async function run(){
 const b=await pw[kind].launch({executablePath:process.env.OJ_BROWSER_BIN,
   args:kind==='chromium'?['--enable-gpu','--use-angle=metal']:[]});
 const errors=[],p=await b.newPage({hasTouch:true,isMobile:true,deviceScaleFactor:3,viewport:{width:951,height:585}});
 p.setDefaultTimeout(8000);
 try{
  p.on('pageerror',e=>errors.push(e.message));
  p.on('console',m=>{if(/^(SCRIPT ERROR|ERROR|SHADER ERROR):/.test(m.text()))errors.push(m.text().slice(0,180))});
  await p.addInitScript(()=>{
   let ui;
   Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:v=>{
    ui=v;const update=v.update,bind=v.bindGame;
    v.bindGame=cb=>{window.drive=cb;return bind.call(v,cb)};
    v.update=function(...a){
     window.play={phase:a[0],actor:a[16],stage:a[3],h:a[1],t:a[6],f:a[7],j:a[8],target:a[11],note:a[10],chain:a[46]};
     return update.apply(this,a);
    }
   }});
   window.af=async n=>{for(let i=0;i<n;i++)await new Promise(requestAnimationFrame)};
   const contacts={};
   const touch=(id,key,y=0,type='start')=>{
    const node=document.getElementById(key),b=node.getBoundingClientRect();
    const x=b.x+b.width*.5,py=b.y+b.height*.5+y;
    const c={clientX:x,clientY:py,identifier:id,target:contacts[id]?.target||document.elementFromPoint(x,py)};
    if(type==='end')delete contacts[id];else contacts[id]=c;
    const ev=new Event('touch'+type,{bubbles:true,cancelable:true});
    Object.defineProperties(ev,{touches:{value:Object.values(contacts)},changedTouches:{value:[c]}});
    c.target.dispatchEvent(ev);
   };
   window.hop=async amount=>{
    const y=-document.getElementById('pad').getBoundingClientRect().width*.29*amount;
    const t0=play.t,h0=play.h;
    touch(1,'pad');touch(1,'pad',y,'move');
    touch(2,'jump');await af(2);touch(2,'jump',0,'end');
    // Keep pressure until the descending foot settles, as read by the HUD.
    let high=h0,prev=play.h,flat=0,previousTime=play.t;
    for(let f=0;f<96;f++){
     await af(1);
     if(play.t<=previousTime)continue;
     high=Math.max(play.h,high);
     flat=play.h<high-.02&&Math.abs(play.h-prev)<.008?flat+1:0;
     prev=play.h;previousTime=play.t;
     if(play.t>t0+.42&&flat>=1)break;
    }
    touch(1,'pad',0,'end');await af(29);return {...play,high};
   };

   const toBlob=HTMLCanvasElement.prototype.toBlob;
   HTMLCanvasElement.prototype.toBlob=function(cb,...args){
    if(this.id==='filmPreview' && window.deferPrint){
     window.finishPrint=()=>toBlob.call(this,cb,...args);
     return;
    }
    return toBlob.call(this,cb,...args);
   };
  });
  const tap=id=>p.locator('#'+id).tap();
  await p.goto(url.href);
  await p.locator('#start[data-state=ready]').tap({timeout:90000});
  await p.evaluate(()=>{drive('pause');drive('quality','full');drive('pause')});
  for(const [width,height,x,actor] of [[951,585,.42,'courier'],[594,368,-.4,'dino'],[390,844,0,'bun']]){
   await p.setViewportSize({width,height});
   const shot=async label=>dir&&p.screenshot({path:dir+'/'+width+'-'+label+'.png',scale:'css'});
   const foot=await p.evaluate(async([x,actor])=>{
    drive('menu');drive('character',actor);drive('night',actor==='bun');drive('start');
    drive('qa_camera_base',x);await af(46);return play;
   },[x,actor]);
   assert.equal(foot.stage,10);assert.equal(foot.actor,actor);assert.match(foot.target,/鏡頭頂/);
   for(const amount of [.55,1]){
    await tap('align');await p.evaluate(()=>af(13));
    const result=await p.evaluate(frac=>hop(frac),amount);
    console.log(width,actor,amount,result.stage,result.h,result.target,result.j);
    assert.equal(result.f,0);assert.equal(result.stage,10);assert.equal(result.j,amount===1?2:1);
    if(amount<1)assert.match(result.target,/相機頂/);
    else assert.match(result.target,/滑板/);
   }
   await shot('top');
   await tap('pause');
   await p.waitForFunction(()=>play.phase==='paused');
   const pause=await p.evaluate(()=>play);
   assert.match(await p.locator('#openFilm').textContent(),/留影/);
   await shot('pause');
   await tap('openFilm');
   const photo=async side=>{
    await p.locator('#filmDownload[href]').waitFor({state:'visible'});
    const info=await p.evaluate(async()=>{
     const a=document.getElementById('filmDownload'),r=await fetch(a.href),blob=await r.blob();
     const img=new Image();img.src=a.href;await img.decode();
     const copy=document.createElement('canvas');
     copy.width=img.naturalWidth;copy.height=img.naturalHeight;
     copy.getContext('2d').drawImage(img,0,0);
     const pixels=c=>c.getContext('2d').getImageData(0,0,c.width,c.height).data;
     const original=pixels(document.getElementById('filmPreview'));
     const png=pixels(copy);
     for(let i=0;i<png.length;i+=127)if(Math.abs(original[i]-png[i])>1)throw Error('PNG differs from preview');
     return [a.download,blob.type,img.naturalWidth,img.naturalHeight,blob.size];
    });
    assert.match(info[0],/\.png$/);assert.deepEqual(info.slice(1,4),['image/png',640,800]);assert.ok(info[4]>20000);
    const [save]=await Promise.all([p.waitForEvent('download'),tap('filmDownload')]);
    const bytes=fs.readFileSync(await save.path());
    assert.equal(bytes.length,info[4]);assert.equal(bytes.subarray(1,4).toString(),'PNG');
    if(dir)fs.writeFileSync(dir+'/'+width+'-'+side+'.png',bytes);
    await shot('view-'+side);
    return bytes;
   };
   assert.equal(await p.locator('#filmPick').inputValue(),'postcard');
   assert.equal(await p.locator('#filmCinema').isVisible(),false);
   const first=await photo('right');
   await tap('filmPlay');
   const second=await photo('left');
   assert(!first.equals(second),'angles differ');
   await p.locator('#filmPick').selectOption('recent');
   await p.waitForFunction(()=>document.querySelector('#filmProgress').value>0);
   assert(await p.locator('#filmCinema').isVisible());assert(!await p.locator('#filmDownload').isVisible());
   await p.evaluate(()=>{window.deferPrint=true});
   await p.locator('#filmPick').selectOption('postcard');
   await p.waitForFunction(()=>window.finishPrint!==undefined);
   await tap('filmClose');
   await p.evaluate(async()=>{window.deferPrint=false;finishPrint();delete window.finishPrint;await af(10)});
   assert(!await p.locator('#filmDownload').getAttribute('href'));
   assert.deepEqual(await p.evaluate(()=>play),pause);
   await tap('openFilm');
   await p.locator('#filmDownload[href]').waitFor({state:'visible'});
   await p.locator('#filmPick').selectOption('recent');
   await tap('filmClose');
   await tap('openFilm');
   assert.equal(await p.locator('#filmPick').inputValue(),'postcard','shortcut preserves its label');
   await p.evaluate(()=>window.dispatchEvent(new Event('pagehide')));
   assert(!await p.locator('#filmPanel').isVisible());assert(!await p.locator('#filmDownload').getAttribute('href'));
   await p.evaluate(async()=>{drive('restart');await af(21);drive('pause');await af(10)});
   assert.equal(await p.locator('#filmPick option[value=postcard]').count(),0);
  }
  // Trigger only on the disposable test page. A real GPU reset needs a device.
  await p.evaluate(async()=>{drive('restart');drive('qa_camera_base',0);await af(46)});
  for(const amount of [.55,1]){
   await tap('align');await p.evaluate(()=>af(13));
   await p.evaluate(frac=>hop(frac),amount);
  }
  await tap('pause');await tap('openFilm');
  await p.locator('#filmDownload[href]').waitFor({state:'visible'});
  const lost=await p.evaluate(async()=>{
   const download=document.getElementById('filmDownload'),preview=document.getElementById('filmPreview');
   const url=download.href,revoked=[],revoke=URL.revokeObjectURL;
   URL.revokeObjectURL=s=>{revoked.push(s);revoke.call(URL,s)};
   const event=new Event('webglcontextlost',{cancelable:true});
   document.getElementById('canvas').dispatchEvent(event);
   await af(2);URL.revokeObjectURL=revoke;
   return {recovery:document.getElementById('graphicsRecovery').open,reel:document.getElementById('filmPanel').open,
    cancelled:event.defaultPrevented,revoked:revoked.includes(url),cleared:!download.hasAttribute('href'),
    size:[preview.width,preview.height],phase:play.phase};
  });
  console.log('WebGL interruption',lost);
  assert.deepEqual(lost,{recovery:true,reel:false,cancelled:true,revoked:true,cleared:true,size:[1,1],phase:'paused'});
  console.log('PASS synthetic WebGL loss releases an open postcard');
  assert.deepEqual(errors,[]);
  console.log('PASS postcard touch climb, pause, two PNGs, replay, stale callback, background, reset',kind,b.version());
 }finally{console.log(errors);await b.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
