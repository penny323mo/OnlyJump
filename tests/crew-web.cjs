// Local release, never an owner's storage. A fresh browser context also
// exercises the real character save and cold reopen in the same namespace.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const pw = require(process.env.PLAYWRIGHT_LIB || 'playwright');
const url = new URL(process.argv[2]);
assert(['127.0.0.1','[::1]','localhost'].includes(url.hostname) && !url.search);
const out = process.env.OJ_SCREENSHOTS;
if (out) fs.mkdirSync(out,{recursive:true});
const roster = [
  ['courier','天台速遞員','均衡'],
  ['bun','滑板仔阿朗','起步'],
  ['fish','飛簷小澄','轉向'],
  ['cone','大力剛','煞車'],
  ['dino','短手暴龍','離邊']
];
const sizes = [[951,585],[844,390],[594,368],[568,320],[667,375],[320,568],[382,580],[390,844],[669,867],[1024,768]];

async function exercise(){
  const browser = await pw[process.env.OJ_BROWSER || 'webkit'].launch({executablePath:process.env.OJ_BROWSER_BIN});
  console.log(browser.version());
  const errors=[];
  try {
    const p = await browser.newPage({hasTouch:true,isMobile:true,deviceScaleFactor:2,viewport:{width:951,height:585}});
    p.setDefaultTimeout(15000);
    p.on('pageerror',e=>errors.push(String(e)));
    p.on('console',m=>{if(/^(SCRIPT ERROR|ERROR|SHADER ERROR):/.test(m.text()))errors.push(m.text())});
    await p.addInitScript(()=>{
      let ui;
      Object.defineProperty(window,'OnlyJumpUI',{get:()=>ui,set:v=>{
        ui=v;
        const update=v.update;
        v.update=function(...a){
          window.game={phase:a[0],actor:a[16],jumps:a[8],height:a[1]};
          return update.apply(this,a);
        };
      }});
    });
    const ready=()=>p.locator('#start[data-state=ready]').waitFor({timeout:90000});
    const tap=id=>p.locator('#'+id).tap();
    const shot=async name=>{
      await p.evaluate(async()=>{await document.fonts.ready;for(let i=0;i<4;i++)await new Promise(requestAnimationFrame)});
      if(out)await p.screenshot({path:path.join(out,name+'.png'),scale:'css'});
    };
    await p.goto(url.href);
    await ready();
    await tap('pickCast');
    await shot('selector');
    const cards = p.locator('#castList button');
    assert.equal(await cards.count(),5);
    for(const [i,[,name,trait]] of roster.entries()){
      const card=cards.nth(i);
      assert.equal(await card.getAttribute('aria-label'),name);
      assert((await card.innerText()).includes(trait),name+' has a visible control trait');
    }
    for(const [width,height] of sizes){
      await p.setViewportSize({width,height});
      await shot('cast-'+width);
      const defects=await p.evaluate(()=>{
        const dialog=document.querySelector('#cast'),bad=[];
        if(dialog.scrollHeight>dialog.clientHeight+1 || dialog.scrollWidth>dialog.clientWidth+1)bad.push('scroll');
        for(const el of dialog.querySelectorAll('button,.portrait,.specialty')){
          const r=el.getBoundingClientRect();
          const top=document.elementFromPoint(r.x+r.width/2,r.y+r.height/2);
          if(!r.width || !r.height || r.x<0 || r.y<0 || r.right>innerWidth || r.bottom>innerHeight ||
            el.scrollWidth>el.clientWidth+1 || el.scrollHeight>el.clientHeight+1 ||
            el.matches('button') && (Math.min(r.width,r.height)<40 || !el.contains(top)))bad.push(el.id||el.textContent||el.className);
        }
        return bad;
      });
      assert.deepEqual(defects,[],width+' × '+height+' '+JSON.stringify(defects));
    }
    await p.setViewportSize({width:844,height:390});
    await tap('turnCast');
    await shot('backs');
    assert.equal(await p.locator('#turnCast').getAttribute('aria-pressed'),'true');
    assert.match(await cards.first().locator('.portrait').evaluate(e=>getComputedStyle(e).backgroundPosition),/100%$/);
    for(const [id,name] of [...roster.slice(1),roster[0]]){
      await p.getByRole('button',{name,exact:true}).tap();
      await p.waitForFunction(id=>game.actor===id,id);
      assert.equal(await p.locator('#chosenCast').innerText(),name);
      await tap('start');
      await p.waitForFunction(()=>game.phase==='playing');
      await shot('roof-'+id);
      await tap('jump');
      await p.waitForFunction(()=>game.jumps===1 && game.height>.6);
      assert.equal(await p.evaluate(()=>game.actor),id);
      await shot('leap-'+id);
      await tap('pause');
      await tap('menu');
      await p.waitForFunction(()=>game.phase==='intro');
      await p.waitForFunction(()=>document.querySelector('#saveStatus').dataset.saveState==='saved');
      await p.reload();
      await ready();
      assert.equal(await p.evaluate(()=>game.actor),id,'character persisted on reopen');
      await tap('pickCast');
      assert.equal(await p.locator('#castList [aria-pressed=true]').getAttribute('aria-label'),name);
      assert.equal(await p.locator('#turnCast').getAttribute('aria-pressed'),'false');
      console.log('PASS selected, jumped and reopened',id);
    }
    await tap('closeCast');
    assert.deepEqual(errors,[]);
    console.log('PASS five crew cards, both views, ten sizes, actual jumps and saved choices');
  } finally {await browser.close()}
}
exercise().catch(e=>{console.error(e);process.exitCode=1});
