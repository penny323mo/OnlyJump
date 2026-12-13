// Run only against an exported local game, in a fresh browser context.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { webkit } = require(process.env.PLAYWRIGHT_LIB || 'playwright');
const poses = require('./duo-viewports.cjs');
const url = new URL(process.argv[2]);
assert(['localhost', '127.0.0.1', '[::1]'].includes(url.hostname));

async function checkIntro(page) {
  // Real unlocks and a bookmark expose a second row of actions. A new player
  // alone would miss collisions with the fixed best-time badge.
  await page.goto(new URL('credits.txt', url).href);
  const current = fs.readFileSync(path.join(__dirname, 'fixtures/pre_collection.cfg'), 'utf8')
    .replace('character="dino"','character="courier"');
  await page.evaluate(current => new Promise((resolve,reject) => {
    const request = indexedDB.open('onlyjump-save',1);
    request.onupgradeneeded = () => request.result.createObjectStore('snapshots');
    request.onerror = () => reject(request.error);
    request.onsuccess = () => {
      const db = request.result;
      const tx = db.transaction('snapshots','readwrite');
      tx.objectStore('snapshots').add({revision:1,current,previous:''},'ascent');
      tx.oncomplete = () => { db.close(); resolve(); };
      tx.onabort = () => reject(tx.error);
    };
  }), current);
  await page.goto(url.href);
  await page.locator('#start[data-state=ready]').waitFor({timeout:60000});
  await page.locator('#resumeAscent').waitFor();
  const sizes = poses.flatMap(([,w,...heights]) => heights.map(h => [w,h]));
  sizes.push([568,320],[667,310],[640,280],[320,480],[390,844],[768,1024],[844,390],[1024,768],[1280,720]);
  const failures = [];
  for (const [width,height] of sizes) {
    await page.setViewportSize({width,height});
    const issues = await page.evaluate(async () => {
      await document.fonts.ready;
      await new Promise(requestAnimationFrame);
      const selector = '.brand,#mute,#nightMode,.intro-content>.route,h1,#introGuide,#intro button,.route-sign';
      const boxes = [...document.querySelectorAll(selector)].map(node => {
        const {left,top,right,bottom,width,height} = node.getBoundingClientRect();
        const label = node.id || node.className || node.tagName;
        return {label,left,top,right,bottom,width,height};
      }).filter(b => b.width && b.height);
      const result = [];
      for (const [i,a] of boxes.entries()) {
        if(a.left<0 || a.top<0 || a.right>innerWidth || a.bottom>innerHeight-3) result.push(a.label+' clipped');
        for (const b of boxes.slice(i+1)) {
          if (Math.min(a.right,b.right)-Math.max(a.left,b.left)>1 &&
              Math.min(a.bottom,b.bottom)-Math.max(a.top,b.top)>1) result.push(a.label+' overlaps '+b.label);
        }
      }
      return result;
    });
    for (const issue of issues) failures.push(width+'×'+height+' '+issue);
  }
  assert.deepEqual(failures,[]);
  console.log('PASS returning-player actions and best time in '+sizes.length+' viewports');
  const night=page.locator('#nightMode');
  assert.equal(await night.getAttribute('aria-pressed'),'false');
  await night.tap();
  const saved=()=>page.locator('#saveStatus[data-save-state=saved]').waitFor({state:'attached',timeout:10000});
  await saved();
  await page.reload();
  await page.locator('#start[data-state=ready]').waitFor({timeout:60000});
  assert.equal(await night.getAttribute('aria-pressed'),'true');
  await page.locator('#resumeAscent').waitFor();
  await page.locator('#start').tap();
  await page.locator('body[data-mode=playing]').waitFor();
  assert(await night.isHidden());
  await page.locator('#pause').tap();
  const report=await page.locator('#report').innerText();
  assert.match(report,/8 次起跳/);
  await page.locator('#hintOptions summary').tap();
  assert(await page.locator('#nightOption').isChecked());
  assert(await page.locator('input[value=oil]').isChecked());
  await page.locator('#nightOption').uncheck();
  await saved();
  assert.equal(await page.locator('#report').innerText(),report);
  assert(await page.locator('input[value=oil]').isChecked());
  await page.reload();
  await page.locator('#start[data-state=ready]').waitFor({timeout:60000});
  assert.equal(await night.getAttribute('aria-pressed'),'false');
  await page.locator('#resumeAscent').waitFor();
  console.log('PASS night and dusk persist independently of oil paint and the resumed climb');
}

(async()=>{
  const browser = await webkit.launch();
  try {
    const page = await browser.newPage({isMobile:true,hasTouch:true,deviceScaleFactor:1});
    const errors=[];
    page.on('pageerror',error=>errors.push(error.message));
    page.on('console',m=>{if(/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text()))errors.push(m.text())});
    await checkIntro(page);
    assert.deepEqual(errors,[]);
  } finally { await browser.close(); }
})().catch(error=>{console.error(error);process.exitCode=1;});
