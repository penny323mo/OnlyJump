// Requires tests/save_web_fixture.gd in a disposable, loopback-only QA export.
const assert=require('node:assert/strict');
const pw=require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url=new URL(process.argv[2]);
assert(['127.0.0.1','localhost','[::1]'].includes(url.hostname));

async function run(){
  const browser=await pw[process.env.OJ_BROWSER || 'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  const errors=[];
  try {
    const page=await browser.newPage({hasTouch:true,isMobile:true,deviceScaleFactor:3,viewport:{width:594,height:368}});
    page.setDefaultTimeout(6500);
    page.on('pageerror',e=>errors.push(e.message));
    page.on('console',m=>{if(/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text()))errors.push(m.text())});
    await page.addInitScript(()=>{
      let ui;
      Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:v=>{
        ui=v;
        const original=v.update, bind=v.bindGame;
        v.bindGame=function(cb){window.drive=cb;return bind.call(this,cb)};
        v.update=function(...a){
          window.current={phase:a[0],id:a[3],elapsed:a[6],practice:a[33],resume:a[36],report:a[64]};
          return original.apply(this,a);
        };
      }});
    });
    const tap=id=>page.locator('#'+id).tap();
    const land=async(id,phase='playing')=>{
      await page.evaluate(id=>drive('qa_land',id),id);
      await page.waitForFunction(([id,phase])=>current.id===id && current.phase===phase,[id,phase]);
      return page.evaluate(()=>Math.round(current.elapsed*100));
    };
    await page.goto(url.href);
    await page.locator('#start[data-state=ready]').waitFor({timeout:90000});
    await tap('start');
    await page.locator('body[data-mode=playing]').waitFor();
    const t=[0,await land(6),await land(12)];
    await page.waitForFunction(start=>current.elapsed>start/100+1,t[2]);
    t.push(await land(18),await land(24,'won'));
    const review=await page.evaluate(()=>JSON.parse(current.report));
    assert.deepEqual(review.times,t.slice(1).map((end,i)=>end-t[i]));
    assert.equal(review.practice,12);
    const durations=await page.locator('#splitRows b').allTextContents();
    assert.deepEqual(durations.map(s=>Math.round((+s.slice(0,2)*60+Number(s.slice(3)))*100)),review.times);
    assert.match(await page.locator('#trainSection').innerText(),/玩具跑車/);
    for(const [width,height] of [[594,368],[844,390],[951,585],[390,844],[1024,768]]){
      await page.setViewportSize({width,height});
      await page.evaluate(async()=>{await document.fonts.ready;for(let i=0;i<5;i++)await new Promise(requestAnimationFrame)});
      if(process.env.OJ_SCREENSHOTS)await page.screenshot({path:process.env.OJ_SCREENSHOTS+'/'+width+'-result.png',scale:'css'});
      const bad=await page.evaluate(()=>{
        const panel=document.querySelector('#overlay .panel'), clip=panel.getBoundingClientRect();
        const bad=[];
        if(panel.scrollWidth>panel.clientWidth+1)bad.push('panel width');
        const title=document.querySelector('#panelTitle'),range=document.createRange();
        range.selectNodeContents(title);
        if(range.getClientRects().length!==1)bad.push('summit title wraps');
        for(const id of ['continue','menu','openFilm','trainSection','flightBook']){
          const control=document.getElementById(id),r=control.getBoundingClientRect();
          if(r.height<36 || r.width<44 || r.top<clip.top || r.bottom>clip.bottom ||
            r.left<clip.left || r.right>clip.right || !control.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)))
            bad.push([id,r.width,r.height,r.top,r.bottom,clip.bottom]);
        }
        return bad;
      });
      assert.deepEqual(bad,[],width+'x'+height+' visible result actions');
      await tap('flightBook');
      assert.match(await page.locator('#flightCard').innerText(),/15 秒/);
      assert.equal(await page.locator('#flightCard li[data-earned]').count(),0,'no awards for skipping');
      await tap('closeFlight');
    }
    await tap('trainSection');
    await page.waitForFunction(()=>current.phase==='playing' && current.id===12 && current.practice);
    assert.equal(await page.evaluate(()=>current.resume),'');
    await tap('pause');
    await page.locator('body[data-mode=paused]').waitFor();
    assert.equal(await page.locator('#flightBook').isVisible(),false,'a practice section does not offer stamps');
    await tap('continue');
    await page.locator('body[data-mode=playing]').waitFor();
    await land(18,'won');
    assert.equal(await page.locator('#splitCard').isVisible(),false);
    assert.equal(await page.locator('#trainSection').isVisible(),false);
    await tap('menu');
    await tap('start');
    await land(24,'won');
    assert.deepEqual(await page.locator('#splitRows b').allTextContents(),['—','—','—','—']);
    assert.equal(await page.locator('#trainSection').isVisible(),false);
    assert.deepEqual(errors,[]);
    console.log('PASS summit report times, five viewport sizes, one-tap practice, practice isolation and skipped stops',review);
  } finally {await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
