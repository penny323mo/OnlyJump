// Run against a disposable local export. No QA scene or pre-existing profile.
const assert=require('node:assert/strict');
const pw=require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url=new URL(process.argv[2]);
assert(['127.0.0.1','localhost','[::1]'].includes(url.hostname));

async function run(){
  const browser=await pw[process.env.OJ_BROWSER || 'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  const errors=[];
  try {
    for(const touch of [true,false]){
      const page=await browser.newPage({hasTouch:touch,isMobile:touch,deviceScaleFactor:touch?3:1,
        viewport:touch?{width:594,height:368}:{width:1366,height:768}});
      page.setDefaultTimeout(5000);
      page.on('pageerror',e=>errors.push(e.message));
      page.on('console',m=>{if(/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text()))errors.push(m.text())});
      await page.goto(url.href);
      const hit=id=>page.locator('#'+id)[touch?'tap':'click']();
      await page.locator('#start[data-state=ready]').waitFor({timeout:90000});
      await hit('start');
      await page.locator('body[data-mode=playing]').waitFor();
      await page.waitForTimeout(320);
      await hit('pause');
      await page.locator('#openFilm').waitFor();
      const sizes=touch?[[594,368],[844,390],[951,585],[390,844],[382,580],[1024,768]]:[[1366,768],[800,420]];
      for(const [width,height] of sizes){
        await page.setViewportSize({width,height});
        await page.evaluate(async()=>{await document.fonts.ready;for(let i=0;i<6;i++)await new Promise(requestAnimationFrame)});
        const invalid=await page.evaluate(()=>{
          const panel=document.querySelector('#overlay .panel'), clip=panel.getBoundingClientRect();
          const bad=[];
          if(panel.scrollTop || panel.scrollWidth>panel.clientWidth+1)bad.push('panel overflow');
          for(const id of ['continue','reset','menu','openFilm','pauseLostProperty','flightBook']){
            const b=document.getElementById(id),r=b.getBoundingClientRect();
            if(r.height<38 || r.width<44 || r.top<clip.top || r.bottom>clip.bottom ||
              r.left<clip.left || r.right>clip.right || !b.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)))
              bad.push([id,Math.round(r.top),Math.round(r.bottom),Math.round(clip.bottom)]);
          }
          return bad;
        });
        assert.deepEqual(invalid,[],width+'x'+height+' pause controls visible and tappable');
        await hit('flightBook');
        await page.locator('#flightCard[open]').waitFor();
        const fit=await page.locator('#flightCard').evaluate(d=>[d.scrollWidth-d.clientWidth,d.scrollHeight-d.clientHeight]);
        assert(fit.every(px=>px<=1),width+'x'+height+' entire ticket visible '+fit);
        if(process.env.OJ_SCREENSHOTS)await page.screenshot({path:process.env.OJ_SCREENSHOTS+'/'+width+'-ticket.png',scale:'css'});
        await hit('closeFlight');
        await page.locator('#flightCard').waitFor({state:'hidden'});
        if(touch){
          await hit('buttonSizes label:last-of-type span');
          assert.equal(await page.locator('body').getAttribute('data-button-size'),'large');
          if(width>=594 && width>height){
            const preview=await page.locator('#jump').boundingBox(), menu=await page.locator('#overlay .panel').boundingBox();
            if(preview)assert(preview.x>=menu.x+menu.width-1,'button preview overlaps menu');
          }
        }
        await hit('controlGuide summary');
        assert.match(await page.locator('#controlGuide').innerText(),touch?/撳「跳躍」/:/空白鍵/);
        await hit('hintOptions summary');
        assert.equal(await page.locator('#controlGuide').evaluate(d=>d.open),false);
        await page.locator('#routeRing').check();
        await page.locator('#routeRing').uncheck();
        await hit('continue');
        await page.locator('body[data-mode=playing]').waitFor();
        if(!touch)assert.equal(await page.evaluate(()=>document.activeElement.id),'canvas');
        await hit('pause');
        assert.equal(await page.locator('#hintOptions').evaluate(d=>d.open),false);
        assert.equal(await page.evaluate(()=>document.activeElement.id),'continue');
        console.log(width,height,'normal, expanded, re-entry');
      }
      await hit('menu');
      await page.locator('body[data-mode=intro]').waitFor();
      await page.close();
    }
    assert.deepEqual(errors,[]);
    console.log('PASS pause actions fit, guide, settings, size preview, focus and return');
  }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
