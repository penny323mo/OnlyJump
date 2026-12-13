// An informal, self-reported scorecard. The fragment is never a save or a game command.
const FiveChallenge=(()=>{
  const scores=[0,20,60,100];
  const sum=marks=>marks.reduce((a,b)=>a+b,0);
  const validTime=cs=>Number.isInteger(cs) && cs>0 && cs<=1e9;
  function read(hash){
    if(hash.length>24)return null;
    const match=/^#five=1-([0-3]{5})-([1-9][0-9]{0,9})$/.exec(hash);
    if(!match || !validTime(Number(match[2])))return null;
    return {marks:Array.from(match[1],i=>scores[i]),cs:Number(match[2])};
  }
  function link(address,{marks,cs}){
    if(marks.length!==5 || !validTime(cs))return null;
    const code=marks.map(p=>scores.indexOf(p)).join('');
    if(!/^[0-3]{5}$/.test(code))return null;
    const url=new URL(address);
    url.search='';
    url.hash='five=1-'+code+'-'+cs;
    return url.href;
  }
  function clock(cs){
    const pad=n=>String(n).padStart(2,'0');
    return pad(Math.floor(cs/6000))+':'+pad(Math.floor(cs/100)%60)+'.'+pad(cs%100);
  }
  const margin=(marks,rival)=>sum(marks)-sum(rival.marks.slice(0,marks.length));
  function outcome(run,rival){
    const diff=margin(run.marks,rival);
    if(diff)return (diff>0?'贏咗 ':'差 ')+Math.abs(diff)+' 分';
    if(run.cs===rival.cs)return '同分同時間';
    return '同分'+(run.cs<rival.cs?'快 ':'慢 ')+(Math.abs(run.cs-rival.cs)/100).toFixed(2)+' 秒';
  }

  function attach({el,phase,begin,paint}){
    const card=el('fiveCard'),field=el('fiveURL'),status=el('shareStatus');
    let pending=true, rival=null, invitation=null, finished=null, shareURL='';
    let lastTicket='',lastPhase='',lead='';
    const show=(ticket,sharing)=>{
      card.dataset.view=sharing?'share':'invite';
      el('cardTitle').textContent=sharing?'發出戰書':'好友約戰';
      el('cardPoints').textContent=sum(ticket.marks);
      el('cardTime').textContent=clock(ticket.cs);
      paint(el('cardMarks'),ticket.marks);
      el('inviteActions').hidden=sharing;
      el('shareActions').hidden=!sharing;
      el('nativeFive').hidden=typeof navigator.share!=='function';
      status.textContent='只分享五站分數同時間';
      if(!card.open)card.showModal();
    };
    function offer(){
      // Only present a new invitation at the title. Retrying always races
      // the same player, even if another link arrived during a jump.
      if(!pending || phase()!=='intro')return;
      if(document.querySelector('dialog[open]:not(#fiveCard)'))return;
      pending=false;
      invitation=read(location.hash);
      if(invitation)show(invitation,false);
      else if(card.open)card.close();
    }
    window.addEventListener('hashchange',()=>{pending=true;offer()});
    document.addEventListener('close',offer,true);
    el('startPrecision').onclick=()=>{
      el('lostPropertyBook').close();
      if(invitation)show(invitation,false);
      else begin();
    };
    el('closeFive').onclick=()=>card.close();
    const play=opponent=>{
      if(phase()!=='intro')return;
      card.close();
      rival=opponent;
      if(rival)paint(el('rivalMarks'),rival.marks);
      begin();
    };
    el('acceptFive').onclick=()=>play(invitation);
    el('soloFive').onclick=()=>play(null);
    el('shareFive').onclick=()=>{
      if(!finished || !shareURL || phase()!=='won')return;
      field.value=shareURL;
      show(finished,true);
    };
    const select=()=>{field.focus();field.select();field.setSelectionRange(0,field.value.length)};
    field.onclick=select;
    el('copyFive').onclick=async()=>{
      const url=shareURL;
      try{
        await navigator.clipboard.writeText(url);
        if(url===shareURL)status.textContent='已複製，可以傳畀朋友';
      }catch{
        if(url!==shareURL || !card.open)return;
        select();
        status.textContent='長按上面條連結，再揀「複製」';
      }
    };
    el('nativeFive').onclick=async()=>{
      const url=shareURL;
      try{
        await navigator.share({title:'OnlyJump · 五跳挑戰',text:'我跳到 '+sum(finished.marks)+' 分，你呢？',url});
      }catch(error){
        if(error.name!=='AbortError' && url===shareURL)status.textContent='未能分享，可以複製連結';
      }
    };

    function update(next,ticket,elapsed){
      if(ticket===lastTicket && next===lastPhase)return lead;
      lastPhase=next;
      if(next==='intro'){
        rival=null;
        offer();
      }
      if(ticket!==lastTicket){
        lastTicket=ticket;
        finished=null;
        shareURL='';
        lead='';
        el('rivalLine').hidden=!ticket || !rival;
        if(ticket && rival){
          const marks=JSON.parse(ticket);
          const diff=margin(marks,rival);
          const gap=diff?(diff>0?'你領先 ':'你落後 ')+Math.abs(diff)+' 分':'平手';
          lead=marks.length?gap:'好友目標 '+sum(rival.marks)+' 分';
          for(const [i,chip] of Array.from(el('rivalMarks').children).entries()){
            chip.toggleAttribute('data-next',i===marks.length);
          }
        }
      }
      if(next==='won' && ticket && !finished){
        finished={marks:JSON.parse(ticket),cs:Math.round(elapsed*100)};
        shareURL=link(location.href,finished);
      }
      el('shareFive').hidden=next!=='won' || !shareURL;
      const compare=el('duelResult');
      compare.hidden=next!=='won' || !finished || !rival;
      if(!compare.hidden){
        el('duelLead').textContent=outcome(finished,rival);
        el('duelTimes').textContent='你 '+clock(finished.cs)+' · 好友 '+sum(rival.marks)+' 分 '+clock(rival.cs);
      }
      return lead;
    }
    offer();
    return update;
  }
  return {read,link,clock,margin,outcome,attach};
})();
if(typeof module!=='undefined')module.exports=FiveChallenge;
