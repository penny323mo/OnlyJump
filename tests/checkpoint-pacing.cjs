// The real Web export, with unlocks supplied in memory only on loopback.
const assert = require('node:assert/strict');
const pw = require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url = new URL(process.argv[2]);
assert(['127.0.0.1','localhost','[::1]'].includes(url.hostname));
url.searchParams.set('temporary','1');

async function run() {
  const browser = await pw[process.env.OJ_BROWSER || 'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  try {
    const page = await browser.newPage({isMobile:true,hasTouch:true,deviceScaleFactor:3,viewport:{width:951,height:585}});
    const errors = [];
    page.on('pageerror',e=>errors.push(e.message));
    page.on('console',m=>{if (/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text())) errors.push(m.text())});
    await page.addInitScript(()=>{
      let ui;
      Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:v=>{
        ui=v;
        v.initialSave=()=>({present:true,previous:'',current:'[run]\npractice_unlocks=266304\nmuted=true\n[display]\nquality="full"\n'});
        const bind=v.bindGame,update=v.update;
        v.bindGame=callback=>{window.drive=callback;return bind.call(v,callback)};
        v.update=(...args)=>{
          window.runner={phase:args[0],ledge:args[3],jumps:args[8],falls:args[7]};
          return update.apply(v,args);
        };
      }});
      const gl=WebGL2RenderingContext.prototype;
      window.draws=window.links=0;
      const storage=gl.renderbufferStorageMultisample;
      gl.renderbufferStorageMultisample=function(target,samples,format,w,h) {
        if (samples===4 && w===1337 && h===822) window.fullMSAA=true;
        return storage.apply(this,arguments);
      };
      for (const name of ['drawElements','drawArrays','drawElementsInstanced','drawArraysInstanced','linkProgram']) {
        const original=gl[name];
        gl[name]=function (...args) {
          if (name==='linkProgram') window.links++;
          else window.draws++;
          return original.apply(this,args);
        };
      }
    });
    await page.goto(url.href);
    await page.locator('#start[data-state=ready]').waitFor({timeout:90000});
    assert.equal(await page.locator('#saveStatus').getAttribute('data-save-state'),'temporary');
    const routes = await page.evaluate(async()=>{
      const frame=()=>new Promise(requestAnimationFrame);
      const results=[];
      for (const id of [0,6,12,18]) {
        if (id) {
          drive('pause');
          drive('menu');
          for (let i=0;i<10;i++) await frame();
        }
        const initial=window.links;
        if (id) drive('practice',id);
        else drive('start');
        for (let i=0;i<35;i++) await frame();
        const samples=[];
        for (let i=0;i<285;i++) {
          if (i<180) drive('look',2*Math.PI/(180*3.55),0);
          if (i===180) drive('stick',.28,0);
          if (i===194) {drive('stick',0,0);drive('jump')}
          const before=window.draws;
          await frame();
          if (i>=180 && window.draws>before) samples.push(window.draws-before);
        }
        samples.sort((a,b)=>a-b);
        const canvas=document.querySelector('#canvas');
        results.push({id,...runner,frames:samples.length,median:samples[samples.length>>1],
          programs:window.links-initial,buffer:[canvas.width,canvas.height]});
      }
      return results;
    });
    console.table(routes);
    assert.equal(await page.evaluate(()=>window.fullMSAA),true);
    assert.deepEqual(errors,[]);
    for (const r of routes) {
      assert.deepEqual(r.buffer,[1337,822]);
      assert.equal(r.phase,'playing');
      assert.equal(r.ledge,r.id);
      assert.equal(r.jumps,1);
      assert.equal(r.falls,0);
      assert(r.frames>=60);
      assert(r.median<({0:310,6:295,12:460,18:345})[r.id],'Draw budget at stop '+r.id);
      assert.equal(r.programs,0,'Unexpected new shader at stop '+r.id);
    }
    console.log('PASS full quality turn, walk and jump at all four section starts');
  } finally { await browser.close() }
}
run().catch(error=>{console.error(error);process.exitCode=1});
