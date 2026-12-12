// Exercise the real export with the shoe directly behind the awning spawn.
const assert = require('node:assert/strict');
const pw = require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url = new URL(process.argv[2] || 'http://127.0.0.1:8137/');
assert(['localhost', '127.0.0.1', '[::1]'].includes(url.hostname));
url.searchParams.set('temporary', '1');

async function run() {
  const engine = process.env.OJ_BROWSER || 'chromium';
  const browser = await pw[engine].launch({executablePath:process.env.OJ_BROWSER_BIN});
  try {
    const page = await browser.newPage({isMobile:true, hasTouch:true,
      viewport:{width:844, height:390}, deviceScaleFactor:1});
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    page.on('console', m => {
      if (/^(SCRIPT ERROR|ERROR):/.test(m.text())) errors.push(m.text());
    });
    // Freeze only the calendar. Game physics and animation frames use real time.
    await page.clock.setFixedTime(new Date('2026-12-11T00:00:00Z'));
    await page.goto(url.href);
    await page.locator('#start[data-state=ready]').waitFor({timeout:90000});
    assert.equal(await page.locator('#saveStatus').getAttribute('data-save-state'), 'temporary');
    await page.locator('#openLostProperty').tap();
    assert.match(await page.locator('#jobRoute').innerText(), /士多布篷 → 錄音帶/);
    await page.locator('#startJob').tap();
    await page.locator('#sectionName').filter({hasText:'委託'}).waitFor();
    const median = await page.evaluate(async () => {
      const frame = () => new Promise(requestAnimationFrame);
      let last = await frame();
      const gaps = [];
      for (let i=0; i<9; i++) {
        const now = await frame();
        gaps.push(now-last);
        last = now;
      }
      return gaps.sort((a,b) => a-b)[4];
    });
    console.log(engine, 'awning median frame time (ms)', median.toFixed(1));
    assert(median < 100, 'Weekly camera stalls while the runner stands under the shoe');
    await page.locator('#jump').tap({timeout:4000});
    await page.waitForTimeout(600);
    await page.locator('#pause').tap({timeout:4000});
    assert.match(await page.locator('#report').innerText(), /1 次起跳/);
    assert.deepEqual(errors, []);
    console.log('PASS weekly awning camera remains responsive and accepts the first jump');
  } finally {
    await browser.close();
  }
}
run().catch(error => { console.error(error); process.exitCode=1; });
