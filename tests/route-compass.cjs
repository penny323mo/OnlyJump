// Original Web export on loopback, no fixtures or changes to world state.
const assert = require('node:assert/strict');
const pw = require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url = new URL(process.argv[2]);
assert(['127.0.0.1','localhost','[::1]'].includes(url.hostname));
async function run() {
  const b = await pw[process.env.OJ_BROWSER || 'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  const errors=[];
  try {
    const p=await b.newPage({isMobile:true,hasTouch:true,deviceScaleFactor:3,viewport:{width:844,height:390}});
    p.setDefaultTimeout(5500);
    p.on('pageerror',e=>errors.push(e.message));
    p.on('console',m=>{if(/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text()))errors.push(m.text())});
    await p.addInitScript(()=>{
      let ui;
      Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:v=>{
        ui=v;
        const bind=v.bindGame, update=v.update;
        v.bindGame=cb=>{window.drive=cb;return bind.call(v,cb)};
        v.update=(...a)=>{window.run={id:a[3],t:a[6],falls:a[7],coins:a.slice(59,63)};return update.apply(v,a)};
      }});
    });
    await p.goto(url.href);
    await p.locator('#start[data-state=ready]').tap({timeout:90000});
    const tap=id=>p.locator('#'+id).tap();
    const bearing=degrees=>p.waitForFunction(d=>{
      const value=Number(document.querySelector('#bearing')?.dataset.degrees);
      return Math.abs(Math.abs(value)-180)<3&&d===180 || Math.abs(value-d)<3;
    },degrees);
    assert.match(await p.locator('#branch').innerText(),/彈床/,'preview the branch before changing heading');
    await bearing(0);
    const walkJump=id=>p.evaluate(async id=>{
      const frame=()=>new Promise(requestAnimationFrame);
      drive('stick',0,-1);
      const start=run.t;
      for(let i=0;i<70 && run.t-start<.30;i++)await frame();
      drive('jump');
      for(let i=0;i<180 && run.id!==id && run.t-start<1.9;i++)await frame();
      drive('stick',0,0);
      for(let i=0;i<13;i++)await frame();
    },id);
    // Before touching the camera, the table is at centre-left in this pose.
    await walkJump(1);
    assert.equal(await p.evaluate(()=>run.id),1);
    const label=await p.locator('#pickupHint').boundingBox();
    assert(label && (label.y+label.height<=134 || label.y>=160 || label.x+label.width<=330 || label.x>=413),
      'keep the first table visible on the default heading without dropping the pickup');
    await tap('pause');await tap('reset');
    if(await p.locator('#abandon').isVisible())await p.locator('#confirmNew').tap();
    await p.locator('body[data-mode=playing]').waitFor();
    for(const degrees of [90,-90,180]){
      await p.evaluate(deg=>drive('look',-deg*Math.PI/180/3.55,0),degrees);
      await bearing(degrees);
      await p.waitForTimeout(210);
      await bearing(degrees);
      await tap('align');
      await bearing(0);
    }
    await tap('branch');await bearing(0);
    assert.match(await p.locator('#nextProp').innerText(),/迷你彈床/);
    await tap('branch');await bearing(0);
    for(let id=1;id<=7;id++){
      if(id>1)await tap('align');
      if(id===2)await p.locator('#coach').waitFor({state:'hidden'});
      await walkJump(id);
      assert.equal(await p.evaluate(()=>run.id),id);
      if(id===1){
        assert.equal(await p.locator('#coach').isVisible(),true);
        assert.match(await p.locator('#coach').innerText(),/對準/);
      }
      if(id===2){
        assert.match(await p.locator('#coach').innerText(),/加速/);
        assert.match(await p.locator('#flight').innerText(),/兩枚郵章/);
        const clear=await p.evaluate(()=>{
          const [x,y,u,v]=run.coins,tag=document.querySelector('#pickupHint');
          if(!(u>x && v>y))return false;
          const rect=tag.getBoundingClientRect();
          return tag.hidden || rect.right<=x*innerWidth || rect.left>=u*innerWidth ||
            rect.bottom<=y*innerHeight || rect.top>=v*innerHeight;
        });
        assert(clear,'the grappling hook callout must leave the airborne stamps visible');
      }
      if(id===3){
        await tap('pause');
        await p.locator('body[data-mode=paused]').waitFor();
        const when=await p.evaluate(()=>run.t);
        const book=p.locator('#flightBook');
        assert(await book.isVisible(),'revisit the flight ticket after the brief HUD cue');
        assert.match(await book.innerText(),/1\s*\/\s*4/);
        await tap('flightBook');
        const card=p.locator('#flightCard');
        assert.match(await card.innerText(),/16 秒/);
        assert.deepEqual(await card.locator('li[data-earned]').evaluateAll(a=>a.map(l=>l.dataset.bit)),['1']);
        assert.match(await card.innerText(),/音響.*黑膠.*琴鍵/);
        if(process.env.OJ_SCREENSHOTS)await p.screenshot({path:process.env.OJ_SCREENSHOTS+'/first-ticket.png',scale:'css'});
        const clips=card.locator('button[data-stamp]:visible');
        assert.equal(await clips.count(),1,'only earned stamps have a clip');
        await clips.first().tap();
        await p.locator('#filmPanel[open]').waitFor();
        assert.equal(await p.locator('#filmPick').inputValue(),'stamp-1');
        assert.equal(await p.locator('#filmCinema').isChecked(),false);
        assert.deepEqual(await p.locator('#filmPreview').evaluate(e=>[e.width,e.height]),[960,540]);
        await p.waitForFunction(()=>document.querySelector('#filmProgress').value>.45);
        if(process.env.OJ_SCREENSHOTS)await p.screenshot({path:process.env.OJ_SCREENSHOTS+'/stamp-clip.png',scale:'css'});
        if(await p.locator('#filmExport').isEnabled()){
          await tap('filmExport');
          await p.locator('#filmDownload').waitFor({timeout:15000});
          const media=await p.evaluate(async()=>{
            const blob=await (await fetch(document.querySelector('#filmDownload').href)).blob();
            const video=document.createElement('video');
            video.muted=true;video.playsInline=true;
            video.src=document.querySelector('#filmDownload').href;
            document.body.append(video);
            const surface=document.createElement('canvas'),ctx=surface.getContext('2d',{willReadFrequently:true});
            surface.width=80;surface.height=45;
            await video.play();
            const frame=()=>{
              ctx.drawImage(video,0,0,80,45);
              return ctx.getImageData(8,6,64,27).data;
            };
            const first=frame();
            let changed=0;
            for(let i=0;i<10;i++){
              await new Promise(resolve=>setTimeout(resolve,120));
              changed=Math.max(changed,frame().filter((n,i)=>Math.abs(n-first[i])>10).length);
            }
            video.pause();
            video.remove();
            return [blob.size,blob.type,video.videoWidth,video.videoHeight,changed];
          });
          console.log('Stamp film bytes, format, pixels, changed colour channels',media);
          assert(media[0]>12000 && media[2]===960 && media[3]===540 && media[4]>100,'landscape export contains moving footage');
        }else console.log('NOT_RUN local ticket recording unavailable in this browser');
        await p.locator('#filmPick').selectOption('recent');
        assert.deepEqual(await p.locator('#filmPreview').evaluate(e=>[e.width,e.height]),[540,960]);
        assert.equal(await p.locator('#filmCinema').isChecked(),true,'restore the normal replay camera');
        assert.equal(await p.locator('#filmDownload').isVisible(),false);
        await tap('filmClose');
        assert.equal(await card.isVisible(),true,'back to the same ticket');
        assert.equal(await p.evaluate(()=>run.t),when);
        for(const [width,height] of [[390,844],[594,368]]){
          await p.setViewportSize({width,height});
          await clips.first().tap();
          await p.waitForFunction(()=>document.querySelector('#filmProgress').value>.4);
          if(process.env.OJ_SCREENSHOTS)await p.screenshot({path:process.env.OJ_SCREENSHOTS+'/stamp-'+width+'.png',scale:'css'});
          const preview=await p.locator('#filmPreview').evaluate(e=>[e.width,e.height]);
          assert.deepEqual(preview,width<height?[540,960]:[960,540],'stamp orientation at opening');
          for(const control of ['filmPick','filmPlay','filmExport','filmClose']){
            const hit=await p.locator('#'+control).evaluate(b=>{
              const r=b.getBoundingClientRect();
              return [r.height,b.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))];
            });
            assert(hit[0]>=38 && hit[1],control+' at '+width+'px '+hit);
          }
          assert.equal(await p.locator('#filmCinema').isChecked(),false);
          await tap('filmClose');
          assert.equal(await card.isVisible(),true);
          assert.equal(await p.evaluate(()=>run.t),when);
        }
        await p.setViewportSize({width:844,height:390});
        await p.keyboard.press('Escape');
        await card.waitFor({state:'hidden'});
        assert.equal(await p.evaluate(()=>run.t),when);
        assert.equal(await p.locator('body').getAttribute('data-mode'),'paused');
        await tap('continue');
        await p.locator('body[data-mode=playing]').waitFor();
        assert.equal(await book.isVisible(),false);
      }
      if(id===7)assert.match(await p.locator('#flight').innerText(),/黑膠.*琴鍵/);
    }
    const stamp=p.locator('#checkpoint');
    assert.match(await stamp.innerText(),/已到達.*錄音帶/);
    await tap('align');
    await p.evaluate(()=>drive('stick',-1,0));
    await p.waitForFunction(()=>run.falls>0);
    await p.evaluate(()=>drive('stick',0,0));
    assert.equal(await p.evaluate(()=>run.id),0);
    assert.match(await stamp.innerText(),/已到達.*錄音帶/);
    assert.match(await p.locator('#notice').innerText(),/起點/);
    await tap('pause');
    assert.equal(await p.locator('#routeRing').isChecked(),false);
    assert.match(await p.locator('#flightBook').innerText(),/1\s*\/\s*4/,'falling does not clear a postmark');
    await tap('reset');
    if(await p.locator('#abandon').isVisible())await tap('confirmNew');
    await p.locator('body[data-mode=playing]').waitFor();
    await tap('pause');
    assert.match(await p.locator('#flightBook').innerText(),/0\s*\/\s*4/,'new run clears the ticket');
    await tap('flightBook');
    assert.equal(await p.locator('#flightCard button[data-stamp]:visible').count(),0);
    assert.equal(await p.locator('#filmPick option[value^="stamp-"]').count(),0,'no stale menu entries');
    assert.deepEqual(errors,[]);
    console.log('PASS Web manual direction, branch preview, action-sensitive tips and reached checkpoint');
  }finally{await b.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
