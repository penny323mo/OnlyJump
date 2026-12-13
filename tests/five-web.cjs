// Stock export only. Two distinct game contexts and no Game or save hooks.
const assert=require('node:assert/strict');
const pw=require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url=new URL(process.argv[2]);
assert(['localhost','127.0.0.1','[::1]'].includes(url.hostname));
url.searchParams.set('temporary','1');
const errors=[];
async function start(browser,fragment){
  const page=await browser.newPage({isMobile:true,hasTouch:true,viewport:{width:844,height:390},deviceScaleFactor:1});
  page.on('pageerror',e=>errors.push(e.message));
  page.on('console',m=>{if(/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text()))errors.push(m.text())});
  await page.goto(url.href+fragment);
  await page.locator('#start[data-state=ready]').waitFor({timeout:60000});
  assert.equal(await page.locator('#saveStatus').getAttribute('data-save-state'),'temporary');
  return page;
}
async function test(browser) {
  const page=await start(browser,'#five=1-12033-1037');
  const at=id=>page.locator('#'+id);
  const tap=id=>at(id).tap({timeout:6000});
  await at('fiveCard').waitFor({timeout:4500});
  assert.equal(await at('cardPoints').innerText(),'280');
  assert.equal(await at('cardTime').innerText(),'00:10.37');
  assert.deepEqual(await at('cardMarks').locator('b').allTextContents(),['20','60','×','100','100']);
  for(const [width,height] of [[320,480],[390,844],[640,280],[568,320],[768,1024],[844,390]]){
    await page.setViewportSize({width,height});
    const fits=await page.evaluate(async()=>{
      await document.fonts.ready;
      await new Promise(requestAnimationFrame);
      const card=document.querySelector('#fiveCard');
      return card.scrollWidth<=card.clientWidth+1 && ['#cardPoints','#cardMarks','#acceptFive','#closeFive'].every(id=>{
        const r=document.querySelector(id).getBoundingClientRect();
        return r.top>=0 && r.left>=0 && r.bottom<=innerHeight && r.right<=innerWidth && r.height>0;
      });
    });
    assert(fits,width+'×'+height+' invitation must fit');
  }
  await tap('closeFive');
  assert(await at('start').isVisible());
  await tap('openLostProperty');
  await tap('startPrecision');
  await tap('acceptFive');
  await at('rivalMarks').waitFor({timeout:5000});
  assert.match(await at('sectionName').innerText(),/好友.*280/);
  await tap('jump');
  await page.waitForTimeout(900);
  await tap('pause');
  assert(await at('shareFive').isHidden());
  await tap('reset');
  await at('rivalMarks').waitFor({timeout:5000});
  assert.equal(await at('precisionScore').innerText(),'0');
  await page.evaluate(()=>location.hash='five=1-33333-200');
  await page.waitForFunction(()=>location.hash.endsWith('-200'));
  assert.match(await at('sectionName').innerText(),/好友.*280/);
  assert(await at('fiveCard').isHidden());
  await tap('pause');
  await tap('menu');
  await at('fiveCard').waitFor({timeout:5000});
  assert.equal(await at('cardPoints').innerText(),'500');
  await tap('soloFive');
  await page.locator('body[data-mode=playing]').waitFor({timeout:5000});
  assert(await at('rivalMarks').isHidden());
  await tap('pause');
  await tap('menu');
  await tap('start');
  await page.locator('body[data-mode=playing]').waitFor({timeout:5000});
  assert(await at('rivalMarks').isHidden() && await at('scoreTicket').isHidden());
  await page.close();
  const normal=await start(browser,'#five=1-33333-5%00');
  assert(await normal.locator('#fiveCard').isHidden());
  await normal.locator('#openLostProperty').tap();
  await normal.locator('#startPrecision').tap();
  await normal.locator('#scoreTicket').waitFor({timeout:5000});
  assert(await normal.locator('#rivalMarks').isHidden());
  assert.deepEqual(errors,[]);
  console.log('PASS six invitation sizes, dismiss, accept, pause, retry, mid-run link, solo, main and malformed link');
}
(async()=>{
  const browser=await pw[process.env.OJ_BROWSER || 'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  try { await test(browser); } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1});
