const assert = require('node:assert/strict');
const { webkit } = require(process.env.PLAYWRIGHT_LIB || 'playwright');

async function run() {
  const browser = await webkit.launch();
  try {
    const page = await browser.newPage({
      viewport: { width: 848, height: 392 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true,
    });
    await page.addInitScript(() => {
      window.drawCount = 0;
      window.programCount = 0;
      const gl = WebGL2RenderingContext.prototype;
      const link = gl.linkProgram;
      gl.linkProgram = function (...args) {
        window.programCount++;
        return link.apply(this, args);
      };
      for (const name of ['drawElements', 'drawArrays', 'drawElementsInstanced', 'drawArraysInstanced']) {
        const draw = gl[name];
        gl[name] = function (...args) {
          window.drawCount++;
          return draw.apply(this, args);
        };
      }
      let ui;
      Object.defineProperty(window, 'OnlyJumpUI', {
        get: () => ui,
        set: bridge => {
          ui = bridge;
          const update = bridge.update;
          bridge.update = (...args) => {
            window.ledge = args[3];
            return update.apply(bridge, args);
          };
          const bind = bridge.bindGame;
          bridge.bindGame = callback => {
            window.drive = callback;
            return bind.call(bridge, callback);
          };
        },
      });
    });
    await page.goto(process.argv[2] || 'http://127.0.0.1:8137/');
    await page.getByRole('button', { name: '開始攀登', exact: true }).tap({ timeout: 90000 });
    const median = await page.evaluate(async () => {
      const frame = () => new Promise(requestAnimationFrame);
      for (let i = 0; i < 25; i++) await frame();
      const draws = [];
      for (let i = 0; i < 150; i++) {
        const direction = i % 60 < 30 ? 1 : -1;
        if (i % 30 === 0) window.drive('stick', direction * .2, 0);
        window.drive('look', direction * .002, 0);
        const before = window.drawCount;
        await frame();
        if (window.drawCount > before) draws.push(window.drawCount - before);
      }
      if (draws.length < 50) throw Error('Too few rendered frames in the rooftop pan');
      return draws.sort((a, b) => a - b)[Math.floor(draws.length / 2)];
    });
    console.log('Rooftop pan, median WebGL draws per rendered frame:', median);
    assert(median < 1100, 'Mobile rooftop shadow rendering exceeded its draw budget');

    // The paper shells and halos are batched, even when all 66 lamps are visible.
    await page.locator('#pause').tap();
    await page.locator('#hintOptions summary').tap();
    await page.locator('#nightOption').check();
    await page.locator('#continue').tap();
    const nightDraws = await page.evaluate(async () => {
      const frame=()=>new Promise(requestAnimationFrame);
      for(let i=0;i<12;i++) await frame();
      const draws=[];
      for(let i=0;i<50;i++){
        const before=window.drawCount;
        await frame();
        if(window.drawCount>before) draws.push(window.drawCount-before);
      }
      if(draws.length<20) throw Error('Too few frames in the lantern scene');
      return draws.sort((a,b)=>a-b)[Math.floor(draws.length/2)];
    });
    console.log('Night rooftop, median WebGL draws per rendered frame:',nightDraws);
    assert(nightDraws<1100,'Night harbour exceeded the rooftop draw budget');
    await page.locator('#pause').tap();
    await page.locator('#hintOptions summary').tap();
    assert(await page.locator('#nightOption').isChecked(),'Night mode must survive the second pause');
    await page.locator('#nightOption').uncheck();
    await page.locator('#saveStatus[data-save-state=saved]').waitFor({state:'attached'});

    // From the shoe, both the starter roof and the container can be in view.
    // Walk the route so the render budget covers this sightline during a jump.
    await page.reload();
    await page.getByRole('button', { name: '開始攀登', exact: true }).tap({ timeout: 90000 });
    const shoeDraws = await page.evaluate(async () => {
      const frame = () => new Promise(requestAnimationFrame);
      // Let the first gameplay frame finish before counting route-specific shaders.
      for (let i = 0; i < 5; i++) await frame();
      const initialPrograms = window.programCount;
      const align = document.getElementById('align');
      const draws = [];
      for (let target = 1; target <= 6; target++) {
        align.click();
        window.drive('stick', 0, -1);
        const start = await frame();
        while (performance.now() - start < 300) await frame();
        window.drive('jump');
        const deadline = performance.now() + 1800;
        while (window.ledge !== target && performance.now() < deadline) {
          const before = window.drawCount;
          await frame();
          const count = window.drawCount - before;
          if (target === 6 && count) draws.push(count);
        }
        window.drive('stick', 0, 0);
        if (window.ledge !== target) throw Error('Missed landing ' + target);
        const chain = document.querySelector('#chain');
        if (!chain.offsetWidth || chain.innerText.trim() !== '連跳 ' + target ||
            chain.hasAttribute('data-wings') !== (target >= 3)) {
          throw Error('Missing paper plane chain at landing ' + target);
        }
        for (let i = 0; i < 8; i++) await frame();
      }
      if (window.programCount !== initialPrograms) {
        throw Error('New WebGL programs during the six-jump chain: ' + (window.programCount - initialPrograms));
      }
      if (draws.length < 12) throw Error('Too few rendered frames on the cassette approach');
      return draws.sort((a, b) => a - b)[Math.floor(draws.length / 2)];
    });
    console.log('Shoe to cassette, median WebGL draws per rendered frame:', shoeDraws);
    assert(shoeDraws <= 765, 'Cassette approach must improve at least 15% from 900 draws');
    await page.locator('#pause').tap();
    assert.match(await page.locator('#report').innerText(), /6 次起跳 · 0 次跌落/);
    assert(await page.locator('#runFacts').isVisible(),'Streak summary visible in the pause card');
    assert.match(await page.locator('#runFacts').innerText(), /最長連跳 6 次/);
    assert.match(await page.locator('#openFilm').innerText(), /金翼領航 ×6/);
    for (const [width,height] of [[844,390],[594,368],[390,844],[382,580]]) {
      await page.setViewportSize({width,height});
      const lines=await page.locator('#runFacts').evaluate(async facts => {
        await document.fonts.ready;
        await new Promise(requestAnimationFrame);
        const label='錄音帶', text=facts.firstChild, start=text.textContent.indexOf(label);
        if (start<0 || facts.scrollWidth>facts.clientWidth+1) return -1;
        const range=document.createRange();
        range.setStart(text,start);
        range.setEnd(text,start+label.length);
        for (const id of ['continue','reset','menu']) {
          const btn=document.getElementById(id), rect=btn.getBoundingClientRect();
          if (rect.height<38 || !btn.contains(document.elementFromPoint(rect.x+rect.width/2,rect.y+rect.height/2))) return -2;
        }
        return new Set(Array.from(range.getClientRects(),r=>Math.round(r.top))).size;
      });
      assert.equal(lines,1,'Checkpoint name stays on one line, pause actions remain reachable at '+width);
    }
    console.log('PASS four pause layouts keep the checkpoint name together after six jumps');
    console.log('PASS six landing stamps, pause summary and gold flight highlight');
  } finally {
    await browser.close();
  }
}
run().catch(error => { console.error(error); process.exitCode = 1; });
