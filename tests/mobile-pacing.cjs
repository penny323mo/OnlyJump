// Real WebGL calls on the unmodified Web export. Do not use wall-clock
// frame times as CI gates: the host's refresh rate and GPU may vary.
const assert=require('node:assert/strict');
const pw=require(process.env.PLAYWRIGHT_LIB||'playwright');
const url=new URL(process.argv[2]);
assert(['localhost','127.0.0.1','[::1]'].includes(url.hostname));
url.searchParams.set('temporary','1');

async function run(){
  const browser=await pw[process.env.OJ_BROWSER||'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  try {
    const page=await browser.newPage({isMobile:true,hasTouch:true,deviceScaleFactor:3,viewport:{width:951,height:585}});
    const errors=[];
    page.on('pageerror',e=>errors.push(e.message));
    page.on('console',m=>{if(/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text()))errors.push(m.text())});
    await page.addInitScript(()=>{
      let ui;
      Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:value=>{
        ui=value;
        const bind=ui.bindGame;
        ui.bindGame=callback=>{window.drive=callback;return bind.call(ui,callback)};
      }});
      const gl=WebGL2RenderingContext.prototype;
      const counts=window.counts={draw:0,link:0,blit:0,depthOnly:0,msaa:[]};
      let colour=true;
      const mask=gl.colorMask,storage=gl.renderbufferStorageMultisample;
      gl.colorMask=function(...rgba){colour=rgba.some(Boolean);return mask.apply(this,rgba)};
      gl.renderbufferStorageMultisample=function(target,samples,format,w,h){
        counts.msaa.push([samples,w,h]);
        return storage.apply(this,arguments);
      };
      for(const method of ['drawElements','drawArrays','drawElementsInstanced','drawArraysInstanced','linkProgram','blitFramebuffer']){
        const original=gl[method],key=method==='linkProgram'?'link':method==='blitFramebuffer'?'blit':'draw';
        gl[method]=function(...args){
          if(key==='draw'&&!colour)counts.depthOnly++;
          counts[key]++;
          return original.apply(this,args);
        };
      }
    });
    await page.goto(url.href);
    await page.locator('#start:enabled').tap({timeout:90000});
    const results=await page.evaluate(async()=>{
      const frame=()=>new Promise(requestAnimationFrame);
      for(let i=0;i<28;i++)await frame();
      const draws=[],copies=[],depth=[],start=counts.link;
      let last=performance.now(),worst=0;
      for(let i=0;i<155;i++){
        if(i===0)drive('stick',.32,0);
        if(i===16){drive('stick',0,0);drive('jump')}
        if(i>=80)drive('look',i<118?.003:-.003,0);
        const d=counts.draw,b=counts.blit,z=counts.depthOnly;
        await frame();
        const now=performance.now();
        worst=Math.max(worst,now-last);
        last=now;
        if(counts.draw>d){
          draws.push(counts.draw-d);
          copies.push(counts.blit-b);
          depth.push(counts.depthOnly-z);
        }
      }
      const median=a=>a.sort((x,y)=>x-y)[a.length>>1];
      const canvas=document.querySelector('#canvas');
      return {frames:draws.length,draws:median(draws),copies:median(copies),newPrograms:counts.link-start,
        worstMs:Math.round(worst),pixels:canvas.width*canvas.height,depthOnly:median(depth),
        msaa4:counts.msaa.some(([samples,w,h])=>samples===4&&w===canvas.width&&h===canvas.height)};
    });
    console.log('First movement, jump and pan',results);
    assert(results.frames>70);
    assert.equal(results.newPrograms,0,'First steps and jump should use prewarmed shaders');
    assert(results.draws<375,'Avoid a second geometry pass over the rooftop');
    assert(results.depthOnly>60&&results.depthOnly<155,'Keep the sun shadow pass without redrawing the city');
    assert(results.msaa4,'Preserve 4x MSAA on the main render target');
    assert(results.copies>=4,'Preserve the multisample and distance focus resolves');
    assert.equal(results.pixels,1337*822,'Retain the original inner display resolution');
    await page.locator('#pause').tap();
    await page.locator('#hintOptions summary').tap();
    const pixels=()=>page.locator('#canvas').evaluate(c=>c.width*c.height);
    const options=page.locator('#quality');
    await options.selectOption('full');
    const full=await pixels();
    await options.selectOption('economy');
    const economy=await pixels();
    await options.selectOption('auto');
    assert(economy<full);
    assert.equal(results.pixels,full);
    assert.equal(await pixels(),results.pixels);
    assert.equal(await page.locator('#saveStatus').getAttribute('data-save-state'),'temporary');
    assert.deepEqual(errors,[]);
    console.log('PASS touch frame budget, prewarmed movement and quality locks', {full,economy});
  }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
