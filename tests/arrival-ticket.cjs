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
      // A mobile encoder can finish after the player has left the camera.
      const encode=HTMLCanvasElement.prototype.toBlob;
      HTMLCanvasElement.prototype.toBlob=function(done,...args){
        if(this.id!=='filmPreview' || !window.holdPrint)return encode.call(this,done,...args);
        window.holdPrint=false;
        return encode.call(this,blob=>{window.deliverOldPrint=()=>done(blob)},...args);
      };
      // A scroll write can force layout. Do it once, after the final text and actions.
      const scroll=Object.getOwnPropertyDescriptor(Element.prototype,'scrollTop');
      window.resets=[];
      Object.defineProperty(Element.prototype,'scrollTop',{...scroll,set(value){
        if(this.matches('#overlay .panel') && document.body.dataset.mode==='won'){
          resets.push([document.getElementById('panelTitle').textContent,
            document.getElementById('continue').textContent,value]);
        }
        scroll.set.call(this,value);
      }});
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
      const view=await page.evaluate(()=>{
        const button=document.getElementById('continue'),panel=document.querySelector('#overlay .panel');
        return {writes:resets.splice(0),focused:document.activeElement===button,scroll:panel.scrollTop,
          title:document.getElementById('panelTitle').textContent,label:button.textContent};
      });
      assert.deepEqual(view.writes,[[view.title,view.label,0]],'one scroll reset with complete results');
      assert.ok(view.focused && !view.scroll,'retry focused at top');
      const bad=[];
      for(const [width,height] of sizes){
        await page.setViewportSize({width,height});
        await page.evaluate(async()=>{await document.fonts.ready;for(let i=0;i<6;i++)await new Promise(requestAnimationFrame)});
        if(out)await page.screenshot({path:path.join(out,run+'-'+width+'.png'),scale:'css'});
        const issues=await page.evaluate(([kind,result])=>{
          const panel=document.querySelector('#overlay .panel'),clip=panel.getBoundingClientRect(),flight=document.querySelector('#flightOutcome'),bad=[];
          if(!panel.parentElement.hasAttribute('data-summit'))bad.push('missing summit');
          if(innerWidth>=840 && clip.left<innerWidth*.27)bad.push('no space beside ticket');
          if(innerWidth===390 && innerHeight===844 && clip.top<innerHeight*.2)bad.push('no space above ticket');
          if(flight.hidden || flight.dataset.arrival!==kind || flight.getAttribute('aria-label')!==result)bad.push('missing race mode or result');
          const marks=[...flight.querySelectorAll('svg g path')].filter(p=>getComputedStyle(p).display!=='none');
          if(marks.length!==1 || !marks[0].classList.contains({late:'departed',gold:'pennant',aboard:'boarding'}[kind]) ||
             !flight.querySelector('strong'))bad.push('missing printed mark or time');
          if(!flight.innerText.includes(result.split(' · ')[1] || result))bad.push('incorrect margin');
          if(panel.scrollWidth>panel.clientWidth+1)bad.push('panel width');
          if(flight.scrollWidth>flight.clientWidth+1)bad.push('ticket width');
          const state=document.getElementById('saveStatus'),sr=state.getBoundingClientRect();
          if(!panel.contains(state) || state.hidden || sr.height<12 || sr.left<clip.left || sr.right>clip.right ||
             sr.bottom>clip.bottom+1 || !state.innerText.includes('暫存模式'))bad.push('hidden save state');
          const practice=document.getElementById('trainSection');
          if(innerWidth===320 && practice.offsetHeight){
            const train=practice.getBoundingClientRect();
            if(train.bottom>clip.bottom-2 || train.height<40 ||
                !practice.contains(document.elementFromPoint(train.x+train.width/2,train.bottom-9)))bad.push('clipped practice action');
          }
          for(const id of ['continue','menu','openFilm','flightOutcome','summitPhoto']){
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
    const portrait=async (run,width,height,label)=>{
      await page.setViewportSize({width,height});
      const at=await page.evaluate(()=>last.t);
      await tap('summitPhoto');
      const pictures=[];
      for(const side of [0,1]){
        if(side)await tap('filmPlay');
        await page.locator('#filmDownload[href]').waitFor({state:'visible'});
        assert.equal(await page.locator('#filmPick').inputValue(),'summit');
        const cs=Math.round(at*100);
        const clock=[Math.floor(cs/6000),Math.floor(cs/100)%60,cs%100].map(v=>String(v).padStart(2,'0'));
        assert.ok((await page.locator('#filmStatus').innerText()).includes(label+' · '+clock[0]+':'+clock[1]+'.'+clock[2]));
        const data=await page.evaluate(async()=>{
          const link=document.getElementById('filmDownload'),image=new Image();
          image.src=link.href;
          await image.decode();
          const copy=document.createElement('canvas');
          copy.width=image.naturalWidth;copy.height=image.naturalHeight;
          copy.getContext('2d').drawImage(image,0,0);
          const pixels=c=>c.getContext('2d').getImageData(0,0,c.width,c.height).data;
          const a=pixels(copy),b=pixels(document.getElementById('filmPreview'));
          for(let i=0;i<a.length;i+=127)if(Math.abs(a[i]-b[i])>1)throw Error('print differs from preview');
          return [copy.width,copy.height,link.download];
        });
        assert.deepEqual(data.slice(0,2),[640,800]);
        assert.match(data[2],/^OnlyJump-24-\d+\.png$/);
        const [download]=await Promise.all([page.waitForEvent('download'),tap('filmDownload')]);
        const bytes=fs.readFileSync(await download.path());
        assert.ok(bytes.length>20000 && bytes.subarray(1,4).toString()==='PNG');
        pictures.push(bytes);
        if(out)fs.writeFileSync(path.join(out,run+'-photo-'+side+'.png'),bytes);
      }
      assert.ok(!pictures[0].equals(pictures[1]),'two views');
      await page.locator('#filmPick').selectOption('finish');
      await page.waitForFunction(()=>!document.getElementById('filmPanel').hasAttribute('data-photo'));
      await tap('filmClose');
      assert.equal(await page.evaluate(()=>document.activeElement.id),'summitPhoto');
      assert.equal(await page.locator('#filmDownload').getAttribute('href'),null);
      assert.equal(await page.evaluate(()=>last.t),at);
      console.log('PASS summit print',run,width,height);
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
    await portrait('caught',594,368,'正式登頂');
    await page.evaluate(()=>{window.holdPrint=true});
    await tap('summitPhoto');
    await page.waitForFunction(()=>typeof window.deliverOldPrint==='function');
    await page.setViewportSize({width:390,height:844});
    await tap('filmClose');
    assert.equal(await page.locator('#filmDownload').getAttribute('href'),null);
    await tap('summitPhoto');
    const link=page.locator('#filmDownload[href]');
    await link.waitFor({state:'visible'});
    const href=await link.getAttribute('href');
    await page.evaluate(()=>window.deliverOldPrint());
    assert.equal(await link.getAttribute('href'),href);
    await page.keyboard.press('Escape');
    await page.locator('#filmPanel').waitFor({state:'hidden'});
    assert.equal(await page.locator('#filmDownload').getAttribute('href'),null);
    assert.equal(await page.evaluate(()=>document.activeElement.id),'summitPhoto');
    console.log('PASS rotate, cancel, reopen and reject delayed photo');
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
    await portrait('missed',390,844,'練習登頂');
    await tap('continue');await phase('playing');
    assert.ok(await outcome.isHidden());
    assert.equal(await page.locator('#overlay[data-summit]').count(),0);
    await page.evaluate(()=>drive('menu'));await phase('intro');
    await tap('start');await phase('playing');
    await target(18);
    await page.waitForFunction(()=>last.t>1);
    await tap('pause');await phase('paused');
    assert.equal(await page.locator('#overlay[data-summit]').count(),0);
    assert.equal(await page.locator('#filmPick option[value=summit]').count(),0);
    assert.ok(await page.locator('#summitPhoto').isHidden());
    await tap('menu');await phase('intro');
    await page.locator('#resumeAscent').waitFor();
    await tap('start');await phase('playing');
    await page.waitForFunction(()=>last.resume && last.id===18);
    await tap('jump');await page.waitForFunction(()=>last.rival>=0);
    await target(24,'won');
    problems.push(...await inspect('aboard','resumed'));
    await portrait('resumed',951,585,'續玩登頂');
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
