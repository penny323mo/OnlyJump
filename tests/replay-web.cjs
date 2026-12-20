// Exported game only. The clip is captured without a microphone or file uploads.
const {strict:assert}=require('node:assert');
const fs=require('node:fs');
const path=require('node:path');
const pw=require(process.env.PLAYWRIGHT_LIB||'playwright');
const url=new URL(process.argv[2]);
assert(['localhost','127.0.0.1','[::1]'].includes(url.hostname));
url.searchParams.set('temporary','1');
const name=process.env.OJ_BROWSER||'webkit';
const run=async()=>{
  const browser=await pw[name].launch({executablePath:process.env.OJ_BROWSER_BIN});
  console.log(name,browser.version());
  const errors=[];
  try {
    const page=await browser.newPage({hasTouch:true,isMobile:true,viewport:{width:844,height:390},deviceScaleFactor:1});
    page.on('pageerror',e=>errors.push(e.message));
    page.on('console',m=>{if(/^(SCRIPT ERROR|ERROR):/.test(m.text())) errors.push(m.text())});
    await page.goto(url.href);
    await page.locator('#start:enabled').tap({timeout:60000});
    await page.waitForTimeout(700);
    await page.locator('#jump').tap();
    await page.waitForTimeout(1150);
    await page.locator('#pause').tap();
    const report=await page.locator('#report').innerText();
    await page.locator('#openFilm').waitFor({timeout:3500});
    await page.locator('#openFilm').tap();
    await page.locator('#filmPanel[open]').waitFor({timeout:3500});
    await page.locator('#filmSlow').check();
    await page.locator('#filmPlay').tap();
    await page.waitForFunction(()=>document.querySelector('#filmProgress').value>.15,null,{timeout:6000});
    await page.locator('#filmSlow').uncheck();
    await page.setViewportSize({width:390,height:844});
    await page.waitForTimeout(500);
    for(const id of ['filmPlay','filmExport','filmClose']){
      const box=await page.locator('#'+id).boundingBox();
      assert(box && box.y>=0 && box.y+box.height<=844 && box.x>=0 && box.x+box.width<=390,'reachable '+id);
    }
    if(process.env.SHOT)await page.screenshot({path:path.join(process.env.SHOT,'replay-'+name+'.png')});
    const button=page.locator('#filmExport');
    assert(await button.isEnabled(),'test browser must support local video export');
    await button.tap();
    const download=page.locator('#filmDownload');
    await download.waitFor({timeout:18000});
    const video=await page.evaluate(async()=>{
      const href=document.querySelector('#filmDownload').href;
      const blob=await (await fetch(href)).blob();
      const video=document.createElement('video');
      video.muted=true;
      video.playsInline=true;
      video.src=href;
      document.body.append(video);
      const surface=document.createElement('canvas');
      surface.width=45;surface.height=80;
      const ctx=surface.getContext('2d',{willReadFrequently:true});
      const pictures=[];
      await video.play();
      for(let tick=0;tick<10;tick++){
        await new Promise(resolve=>setTimeout(resolve,125));
        ctx.drawImage(video,0,0,45,80);
        pictures.push(Array.from(ctx.getImageData(5,19,34,41).data));
      }
      video.pause();
      const result=[blob.size,blob.type,video.videoWidth,video.videoHeight,
        new Set(pictures[0]).size,Math.max(...pictures.map(p=>p.filter((n,i)=>Math.abs(n-pictures[0][i])>10).length))];
      video.remove();
      return result;
    });
    console.log('clip bytes, mime, dimensions, shades and changed channels',video);
    assert(video[0]>12000 && video[2]*16===video[3]*9 && video[4]>40 && video[5]>55,'portrait video must contain moving, rendered gameplay');
    if(process.env.SHOT){
      const pending=page.waitForEvent('download',{timeout:6000});
      await download.click();
      const file=await pending;
      const dest=path.join(process.env.SHOT,name+'-'+file.suggestedFilename());
      await file.saveAs(dest);
      assert.equal(fs.statSync(dest).size,video[0]);
    }
    await page.locator('#filmClose').tap();
    assert.equal(await page.locator('body').getAttribute('data-mode'),'paused');
    assert.equal(await page.locator('#report').innerText(),report);
    await page.locator('#continue').tap();
    await page.locator('#jump').tap();
    await page.waitForTimeout(550);
    await page.locator('#pause').tap();
    assert.match(await page.locator('#report').innerText(),/2 次起跳/);
    await page.locator('#openFilm').tap();
    await page.evaluate(()=>{
      const start=MediaRecorder.prototype.start;
      MediaRecorder.prototype.start=function(...args){
        MediaRecorder.prototype.start=start;
        window.activeReel=this;
        this.addEventListener('stop',()=>{window.reelStopped=true},{once:true});
        return start.apply(this,args);
      };
    });
    await button.tap();
    await page.waitForFunction(()=>window.activeReel?.state==='recording');
    await page.evaluate(()=>document.getElementById('canvas').dispatchEvent(new Event('webglcontextlost',{cancelable:true})));
    await page.waitForFunction(()=>window.reelStopped,null,{timeout:6000});
    const stop=await page.evaluate(()=>{
      const reel=window.activeReel;
      return [reel.state,reel.stream.getTracks().map(t=>t.readyState),document.getElementById('filmPanel').open,
        document.getElementById('graphicsRecovery').open,document.getElementById('filmDownload').hasAttribute('href'),
        document.getElementById('filmPreview').width,document.body.dataset.mode];
    });
    assert.deepEqual(stop,['inactive',['ended'],false,true,false,1,'paused']);
    console.log('PASS synthetic context loss during live export releases tracks and late stop cannot publish a URL');
    assert.deepEqual(errors,[]);
    console.log('PASS local portrait replay, decoded moving video, pause isolation and input after closing');
  } finally {await browser.close()}
};
run().catch(e=>{console.error(e);process.exitCode=1});
