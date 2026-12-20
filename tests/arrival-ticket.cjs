// Run only against an isolated Web QA export on loopback.
const assert=require('node:assert/strict'), fs=require('node:fs'), path=require('node:path');
const pw=require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url=new URL(process.argv[2]);
assert(['127.0.0.1','localhost','[::1]'].includes(url.hostname));
const out=process.env.OJ_SCREENSHOTS;
if(out)fs.mkdirSync(out,{recursive:true});
const sizes=[[951,585],[844,390],[594,368],[390,844],[320,568],[568,320],[667,375],[1024,768]];
async function test(){
  const b=await pw[process.env.OJ_BROWSER || 'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  const errors=[];
  try{
    const page=await b.newPage({hasTouch:true,isMobile:true,deviceScaleFactor:2,viewport:{width:951,height:585}});
    page.setDefaultTimeout(12000);
    page.on('pageerror',e=>errors.push(String(e)));
    page.on('console',m=>{if(/^(SCRIPT ERROR|SHADER ERROR|ERROR):/.test(m.text()))errors.push(m.text())});
    await page.addInitScript(()=>{
      let ui;
      Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:v=>{
        ui=v;
        const update=v.update,bind=v.bindGame;
        v.bindGame=cb=>{window.drive=cb;return bind.call(v,cb)};
        v.update=function(...a){
          window.last={phase:a[0],id:a[3],t:a[6],jump:a[8],practice:a[33],resume:a[37],result:a[57],rival:a[63],arrival:a[67]};
          return update.apply(this,a);
        };
      }});
    });
    await page.goto(url.href+'?temporary=1');
    await page.locator('#start[data-state=ready]').waitFor({timeout:90000});
    const tap=id=>page.locator('#'+id).tap();
    const phase=mode=>page.locator('body[data-mode='+mode+']').waitFor();
    const target=async (i,mode='playing')=>{
      await page.evaluate(n=>drive('qa_land',n),i);
      await page.waitForFunction(([n,mode])=>last.id===n && last.phase===mode,[i,mode]);
    };
    const outcome=page.locator('#flightOutcome');
    const inspect=async (kind,run)=>{
      const result=await page.evaluate(()=>last.result);
      assert.equal(await page.evaluate(()=>last.arrival),kind);
      assert.match(result,kind==='late'?/遲/:/趕上/);
      const bad=[];
      for(const [width,height] of sizes){
        await page.setViewportSize({width,height});
        await page.evaluate(async()=>{await document.fonts.ready;for(let i=0;i<6;i++)await new Promise(requestAnimationFrame)});
        if(out)await page.screenshot({path:path.join(out,run+'-'+width+'.png'),scale:'css'});
        const issues=await page.evaluate(([kind,result])=>{
          const panel=document.querySelector('#overlay .panel'),clip=panel.getBoundingClientRect(),flight=document.querySelector('#flightOutcome'),bad=[];
          if(flight.hidden || flight.dataset.arrival!==kind || flight.getAttribute('aria-label')!==result)bad.push('missing race mode or result');
          const marks=[...flight.querySelectorAll('svg g path')].filter(p=>getComputedStyle(p).display!=='none');
          if(marks.length!==1 || !marks[0].classList.contains({late:'departed',gold:'pennant',aboard:'boarding'}[kind]) ||
             !flight.querySelector('strong'))bad.push('missing printed mark or time');
          if(!flight.innerText.includes(result.split(' · ')[1] || result))bad.push('incorrect margin');
          if(panel.scrollWidth>panel.clientWidth+1)bad.push('panel width');
          if(flight.scrollWidth>flight.clientWidth+1)bad.push('ticket width');
          for(const id of ['continue','menu','openFilm','flightOutcome']){
            const v=document.getElementById(id),r=v.getBoundingClientRect();
            if(r.height<35 || r.width<44 || r.top<clip.top-1 || r.bottom>clip.bottom+1 || r.left<clip.left-1 || r.right>clip.right+1 ||
               !v.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)))bad.push([id,r.top,r.bottom,r.height,clip.bottom]);
          }
          return bad;
        },[kind,result]);
        if(issues.length)bad.push([width,issues]);
      }
      console.log('Arrival',run,result,JSON.stringify(bad));
      return bad;
    };
    await tap('start');await phase('playing');
    for(const stop of [6,12,18])await target(stop);
    await tap('jump');
    await page.waitForFunction(()=>last.jump>=1 && last.rival>=0);
    await target(24,'won');
    const problems=await inspect('aboard','caught');
    // Renderer-only boundary cases. Exercise the actual ticket function and
    // restore the real verdict synchronously. No game clock or save is edited.
    const slips=await page.evaluate(()=>{
      const pass=document.getElementById('flightOutcome');
      const cases=[
        ['gold','趕上尾班飛船 · 早 0.01 秒 · 齊章金旗'],
        ['aboard','準時趕上尾班飛船'],
        ['gold','準時趕上尾班飛船 · 齊章金旗'],
        ['late','尾班飛船 · 遲 <0.01 秒 · 齊章金旗']
      ];
      const actual=cases.map(([kind,words])=>{
        showArrival(kind,words);
        const marks=[...pass.querySelectorAll('svg g path')].filter(p=>getComputedStyle(p).display!=='none');
        return [marks.map(m=>m.getAttribute('class')),pass.getAttribute('aria-label')===words,
          words.split(' · ').every(part=>pass.innerText.includes(part)),pass.scrollWidth<=pass.clientWidth+1];
      });
      showArrival(last.arrival,last.result);
      return actual;
    });
    assert.deepEqual(slips,['pennant','boarding','pennant','departed'].map(mark=>[[mark],true,true,true]));
    console.log('PASS renderer only, gold, exact time and late flag');
    await tap('openFilm');
    await page.locator('#filmPanel[open]').waitFor();
    await tap('filmClose');
    await phase('won');
    assert.equal(await outcome.getAttribute('aria-label'),await page.evaluate(()=>last.result));
    await tap('menu');await phase('intro');
    assert.ok(await outcome.isHidden());
    assert.equal(await outcome.getAttribute('data-arrival'),null);
    assert.equal(await outcome.getAttribute('aria-label'),null);
    await page.evaluate(()=>drive('practice',18));await phase('playing');
    await page.waitForFunction(()=>last.id===18 && last.t>.5);
    await tap('jump');await page.waitForFunction(()=>last.rival>=0);
    await page.waitForFunction(()=>last.t>16.5,null,{timeout:38000});
    await target(24,'won');
    problems.push(...await inspect('late','missed'));
    await tap('continue');await phase('playing');
    assert.ok(await outcome.isHidden());
    await page.evaluate(()=>drive('menu'));await phase('intro');
    await tap('start');await phase('playing');
    await target(18);
    await page.waitForFunction(()=>last.t>1);
    await tap('pause');await phase('paused');
    await tap('menu');await phase('intro');
    await page.locator('#resumeAscent').waitFor();
    await tap('start');await phase('playing');
    await page.waitForFunction(()=>last.resume && last.id===18);
    await tap('jump');await page.waitForFunction(()=>last.rival>=0);
    await target(24,'won');
    problems.push(...await inspect('aboard','resumed'));
    await tap('menu');await phase('intro');
    await tap('start');await phase('playing');
    await target(24,'won');
    assert.ok(await outcome.isHidden());
    assert.equal(await outcome.getAttribute('data-arrival'),null);
    assert.equal(await outcome.locator('strong').textContent(),'');
    assert.deepEqual(errors,[]);
    assert.deepEqual(problems,[]);
    console.log('PASS distinct arrival ticket, eight sizes, replay, resume, restart and no-race finish');
  }finally{await b.close()}
}
test().catch(e=>{console.error(e);process.exitCode=1});
