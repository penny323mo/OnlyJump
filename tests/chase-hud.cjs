// Exercise the exported HUD at exact timer boundaries on an isolated local page.
// Full-course tests cover real gameplay. Only this layout test supplies display values.
const assert=require('node:assert/strict');
const pw=require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url=new URL(process.argv[2]);
assert(['127.0.0.1','localhost','[::1]'].includes(url.hostname));
url.searchParams.set('temporary','1');

async function test(){
  const engine=process.env.OJ_BROWSER || 'webkit';
  const browser=await pw[engine].launch({executablePath:process.env.OJ_BROWSER_BIN});
  const errors=[];
  try {
    const page=await browser.newPage({isMobile:true,hasTouch:true,deviceScaleFactor:2,viewport:{width:951,height:585}});
    page.on('pageerror',e=>errors.push(e.message));
    page.on('console',m=>{if(m.text().startsWith('Stick clearance '))console.log(m.text())});
    page.on('console',m=>{if(/^(SCRIPT ERROR|ERROR|SHADER ERROR):/.test(m.text()))errors.push(m.text())});
    await page.addInitScript(()=>{
      // OnlyJumpUI.update follows the positional web.update call in ascent.gd.
      // Keep the bridge contract in one place and only override these fields.
      const field={phase:0,height:1,ledge:3,target:11,fork:14,remaining:29,checkpoint:30,practice:33,preview:50,flight:56,rush:58,rival:63};
      let bridge;
      Object.defineProperty(window,'OnlyJumpUI',{get:()=>bridge,set:ui=>{
        bridge=ui;
        const update=ui.update;
        ui.update=function(...args){
          if(args[field.phase]==='playing' && !window.paint){
            if(typeof args[field.rival]!=='number' || typeof args[field.flight]!=='string' ||
               typeof args[field.rush]!=='boolean' || typeof args[field.height]!=='number' ||
               typeof args[field.remaining]!=='number' || typeof args[field.practice]!=='string')throw Error('Check the OnlyJumpUI.update contract');
            window.paint=(cue,progress,rush,phase='playing',meters)=>{
              const sample=args.slice();
              sample[field.phase]=phase;
              sample[field.ledge]=meters?.ledge ?? 19;
              if(meters){
                sample[field.height]=meters.height;
                sample[field.remaining]=meters.remaining;
                sample[field.practice]=meters.practice;
                if(meters.branch===false){
                  sample[field.target]='天台太陽傘';
                  sample[field.fork]=false;
                  sample[field.preview]='';
                  sample[field.checkpoint]=meters.practice;
                }
                if(meters.branch){
                  sample[field.target]='木衣夾';
                  sample[field.fork]=true;
                  sample[field.preview]='搭吊籃';
                  sample[field.checkpoint]=meters.practice;
                }
              }
              sample[field.flight]=cue;
              sample[field.rush]=rush;
              sample[field.rival]=progress;
              update.apply(ui,sample);
            };
          }
          return update.apply(ui,args);
        };
      }});
    });
    await page.goto(url.href);
    await page.locator('#start[data-state=ready]').tap({timeout:90000});
    await page.waitForFunction(()=>window.paint!==undefined);
    await page.evaluate(()=>document.fonts.ready);
    for(const [width,height] of [[951,585],[594,368],[844,390],[390,844],[320,568],[1024,768]]){
      await page.setViewportSize({width,height});
      await page.waitForFunction(([w,h])=>innerWidth===w && innerHeight===h,[width,height]);
      const result=await page.evaluate(()=>{
        const flight=document.getElementById('flight'), rail=document.getElementById('chase');
        const rect=n=>n.getBoundingClientRect();
        const fail=reason=>{throw Error(innerWidth+'px '+reason)};
        const sample=n=>{
          const progress=1-n/180, seconds=(n/10).toFixed(1);
          const label='追飛船　'+seconds+' 秒';
          paint(label,progress,n<=30);
          if(flight.hidden || rail.hidden || flight.textContent!==label || flight.hasAttribute('data-rush')!==(n<=30))fail('cue '+label);
          const boat=rect(rail.querySelector('svg')), track=rect(rail);
          if(Math.abs(boat.width-18)>.001 || Math.abs(boat.left+boat.width/2-track.left-track.width*progress)>=1)fail('ship '+label);
          const timer=flight.querySelector('[role=timer]');
          if(!timer || timer.hidden || timer.getAttribute('aria-label')!==label)fail('missing accessible clock '+label);
          if(timer.dataset.prefix!=='追飛船　')fail('missing flight title');
          const slots=Array.from(timer.querySelectorAll('i'));
          const digits=seconds.replace('.','').padStart(3,' ');
          if(slots.length!==3)fail('digit count');
          slots.forEach((slot,i)=>{
            const pane=rect(slot), strip=rect(slot.firstElementChild);
            const index=(pane.top-strip.top)/pane.height;
            if(!pane.height || Math.abs(index-(digits[i]===' '?10:+digits[i]))>.025 ||
               pane.left<rect(flight).left || pane.right>rect(flight).right+.1)fail('digit '+i+' at '+label+' index '+index);
          });
          return timer;
        };
        const timer=sample(180);
        const mutations=new MutationObserver(()=>{});
        mutations.observe(timer,{subtree:true,childList:true,characterData:true});
        let width;
        for(let n=179;n>=0;n--){
          if(sample(n)!==timer)fail('timer replaced');
          const w=rect(timer).width;
          if(width!==undefined && Math.abs(width-w)>.1)fail('clock shifted at '+n);
          width=w;
        }
        if(mutations.takeRecords().length)fail('visible countdown rebuilt');
        mutations.disconnect();
        paint('追飛船　最後一跳',.95,true);
        if(!timer.hidden || flight.innerText!=='追飛船　最後一跳')fail('plain text fallback');
        for(const cue of ['飛船開咗 · 仍可登頂','黑膠 → 琴鍵　4.5 秒','起跳追飛船 · 15 秒','']){
          paint(cue,-1,false);
          if(!rail.hidden || !timer.hidden || flight.hidden!==!cue || flight.textContent!==cue)fail('stale '+cue);
        }
        sample(21);
        paint('',-1,false,'paused');
        if(!rail.hidden || !flight.hidden)fail('pause');
        sample(109);
        // Only the height values change. An airborne player must not move the
        // progress rail, the metres unit or the decimal points across the screen.
        const card=document.querySelector('.alt-card'), unit=card.querySelector('.number small');
        const current=document.getElementById('height'), left=document.getElementById('remainingHeight');
        const destination=document.querySelector('.destination'), label=document.getElementById('distanceLabel');
        const suffix=document.createRange();
        suffix.selectNodeContents(left.parentElement.lastChild);
        if(suffix.toString().trim()!=='m')fail('missing remaining metres unit');
        function decimal(node){
          const range=document.createRange(), i=node.textContent.indexOf('.');
          range.setStart(node.firstChild,i);
          range.setEnd(node.firstChild,i+1);
          return rect(range).left;
        }
        const originalHeight=current.firstChild, originalDistance=left.firstChild;
        const readings=new MutationObserver(()=>{});
        for(const node of [current,left])readings.observe(node,{childList:true,subtree:true,characterData:true});
        for(const practice of ['','失物招領枱']){
          let origin;
          const probe=(height,remaining)=>{
            paint('追飛船　12.3 秒',.32,false,'playing',{height,remaining,practice});
            if(current.textContent!==height.toFixed(1) || left.textContent!==remaining.toFixed(1) ||
               label.textContent!==(practice?'距段尾':'距頂'))fail('metre values');
            if(!rect(current).width || !rect(left).width || !rect(unit).width ||
               rect(unit).right>rect(label).left || rect(left).right>rect(card).right ||
               !rect(suffix).width || rect(suffix).right>rect(card).right || rect(suffix).left<rect(left).right-.5 ||
               rect(suffix).bottom>rect(destination).top || rect(current).left<rect(card).left ||
               rect(card).right>innerWidth || rect(card).width>210)fail('metre layout '+rect(card).width);
            const coords={card:rect(card).right,unit:rect(unit).left,altitude:decimal(current),
              distance:decimal(left),metres:rect(suffix).right,row:rect(destination).top,
              rowLeft:rect(destination).left,rowRight:rect(destination).right,rowBottom:rect(destination).bottom,
              start:rect(rail).left,end:rect(rail).right};
            if(!origin)origin=coords;
            for(const key in coords){
              if(Math.abs(coords[key]-origin[key])>.5)fail(key+' shifted at '+height+' m: '+origin[key]+' to '+coords[key]);
            }
          };
          for(let i=0;i<=220;i++)probe(i/10,Math.max(0,207-i)/10);
          for(const i of [109,100,99,98,11,1,0])probe(i/10,(207-i)/10);
          probe(0,29.6);
        }
        const changes=readings.takeRecords();
        readings.disconnect();
        if(!changes.length || changes.some(change=>change.type==='childList') ||
            originalHeight!==current.firstChild || originalDistance!==left.firstChild)
          fail('metre text nodes replaced');
        // The finish can come into view while the ship is still moving.
        // Dropping the fork button must not drag the race sideways.
        const fork=document.getElementById('branch');
        let fixed,buttonWidth;
        for(const branch of [true,false,true]){
          paint('追飛船　12.3 秒',.32,false,'playing',
            {height:16.4,remaining:4.3,practice:'失物招領枱',branch});
          const edges=[rect(card).width,rect(left).right,rect(rail).left,rect(rail).right];
          if(fork.hidden===branch)fail('fork visibility');
          if(branch)buttonWidth=rect(fork).width;
          if(fixed && edges.some((x,i)=>Math.abs(x-fixed[i])>.5))fail('fork changed chase width '+fixed+' to '+edges);
          fixed=edges;
        }
        if(buttonWidth<68.3)fail('fork touch width '+buttonWidth);
        // Keep the ship and deadline in sight when the last fork goes away.
        const lap=(ledge,branch,rush=false,progress=.72,phase='playing')=>{
          const cue=progress<0?'飛船開咗 · 仍可登頂':rush?'追飛船　2.9 秒':'追飛船　4.2 秒';
          paint(cue,progress,rush,phase,{height:18,remaining:2.7,practice:'失物招領枱',ledge,branch});
          return [rect(rail).top,rect(timer).top,rect(timer).left,rect(card).bottom,
            rect(card).width,rect(rail).left,rect(rail).right,rect(left).right];
        };
        const reference=lap(21,true);
        const straight=lap(22,false);
        if(Math.abs(straight[0]-reference[0])>.5)fail('last fork shifted track '+reference[0]+' to '+straight[0]);
        const flag=document.getElementById('finishFlag');
        if(!flag)fail('missing finish flag');
        for(const [ledge,branch,rush,text] of [
          [22,false,false,'餘 2 站'],[23,false,true,'最後一站'],[23,false,false,'最後一站'],
          [22,true,true,''],[21,false,false,''],[21,true,false,'']
        ]){
          const pose=lap(ledge,branch,rush);
          if(pose.some((v,i)=>Math.abs(v-reference[i])>.5))fail('chase shifted '+reference+' to '+pose);
          if(flag.hidden!==!text || fork.hidden===branch)fail('incorrect finish state');
          if(text && (flag.textContent!==text || rect(flag).width<=0 ||
              rect(flag).left<rect(document.getElementById('nextProp')).right+5 ||
              rect(flag).right>rect(destination).right+.5 || flag.scrollWidth>flag.clientWidth+1))fail('finish label '+text);
        }
        for(const [rival,phase] of [[-1,'playing'],[.5,'paused'],[.5,'interrupted']]){
          lap(23,false,false,rival,phase);
          if(!flag.hidden || !rail.hidden)fail('finish flag outlived race');
        }
        const fill=document.getElementById('progress');
        for(let i=0;i<=24;i++){
          lap(i,false);
          const track=rect(fill.parentElement);
          if(!track.width || Math.abs(rect(fill).left-track.left)>.5 ||
             Math.abs(rect(fill).width-track.width*i/24)>.5)fail('route fill at '+i);
        }
        if(innerWidth>innerHeight && innerHeight<=414){
          const pad=document.getElementById('pad'), branch=document.getElementById('branch');
          for(const rush of [false,true]){
            paint(rush?'追飛船　2.9 秒':'追飛船　13.5 秒',.2,rush,'playing',
              {height:16.4,remaining:4.3,practice:'失物招領枱',branch:true});
            const gap=rect(pad).top-rect(card).bottom;
            console.log('Stick clearance '+innerWidth+'×'+innerHeight+' '+(rush?'rush':'normal')+' '+gap+' px');
            if(!rect(rail).width || !rect(pad).width || rect(branch).height<36 ||
               !rect(document.getElementById('checkpoint')).width || gap<2)fail('chase card to pad gap '+gap);
          }
        }
        return width;
      });
      assert(result>0);
      console.log(engine,width,height,'clock width',result);
    }
    assert.deepEqual(errors,[]);
    console.log('PASS stable finish flag on both axes, rush and all 25 progress positions');
    console.log('PASS chase width stays fixed with and without a fork');
    console.log('PASS stable altitude and chase track, climb, descent and practice in 6 sizes');
    console.log('PASS chase HUD 181 values × 6 sizes, ship, rush, expiry, pause and return');
  }finally{await browser.close()}
}
test().catch(e=>{console.error(e);process.exitCode=1});
