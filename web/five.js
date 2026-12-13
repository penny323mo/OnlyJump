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

  // Offsets in centimetres, right and forward from the previous station.
  // A skipped landing has no coordinates. Never infer a hit from its score.
  const distance=hit=>hit?Math.hypot(...hit):Infinity;
  function focusStop(offsets){
    return offsets.reduce((best,hit,i)=>distance(hit)>distance(offsets[best])?i:best,0);
  }
  function advice(hit,points){
    if(!hit)return '未落到目標，對準再試一次';
    if(points===100)return '正中金心！保持呢個節奏';
    const [x,y]=hit;
    if(Math.abs(x)>Math.abs(y))return x>0?'偏右，試吓向左微調':'偏左，試吓向右微調';
    return y>0?'跳過龍，試吓早少少起跳':'差少少，試吓遲啲起跳';
  }
  function coach(el,train){
    const chart=el('landingLab'),row=el('finalMarks');
    const names=Array.from(document.querySelectorAll('.fiveStops span'),s=>s.textContent);
    let round=null;
    function show(i,attempt,drill){
      const current=i===drill-1;
      const hit=current?attempt.offsets[0]:round.offsets[i];
      const old=current?round.offsets[i]:null;
      const points=current?attempt.marks[0]:round.marks[i];
      const cm=hit?Math.round(distance(hit)):null;
      el('aimStop').textContent=(current?'今跳':'第 '+(i+1)+' 跳')+' · '+names[i];
      el('aimGap').textContent=hit?'距靶心 '+cm+' cm':current?'未命中':'跳過咗';
      el('aimTip').textContent=advice(hit,points);
      el('trainJump').textContent=current?'再練呢一跳 ↗':'專練呢一跳 ↗';
      el('trainJump').onclick=()=>train(i+1);
      // Fit both contacts on a single scale. The engine owns the two radii.
      const scale=83/Math.max(round.sea+12,hit?distance(hit):0,old?distance(old):0);
      for(const key of ['gold','sea'])el('ring-'+key).setAttribute('r',round[key]*scale);
      for(const [id,point] of [['oldFoot',old],['newFoot',hit]]){
        const marker=el(id);
        marker.style.display=point?'':'none';
        if(point)marker.setAttribute('transform','translate('+point[0]*scale+' '+(-point[1]*scale)+')');
      }
      for(const [j,button] of Array.from(row.querySelectorAll('button')).entries()){
        button.setAttribute('aria-pressed',String(i===j));
      }
      el('aimKey').textContent=old?'○ 原局　● 今跳':'由上一站向前望 ↑';
      el('aimPlot').setAttribute('aria-label',hit?
        '相對靶心，'+(hit[0]<0?'左':'右')+Math.round(Math.abs(hit[0]))+' 厘米，'+(hit[1]<0?'前差':'超出')+Math.round(Math.abs(hit[1]))+' 厘米':'未有落點');
    }
    return (data,drill)=>{
      chart.hidden=!data;
      if(!data){
        for(const button of row.querySelectorAll('button')){
          button.parentNode.textContent=button.firstChild.textContent;
        }
        return;
      }
      const attempt=JSON.parse(data);
      if(!drill)round=attempt;
      el('pickLanding').textContent=drill?'原局分數 · 揀一站再練':'撳分數睇落點';
      // Only a full run supplies the score strip. Drills never replace it.
      for(const [i,chip] of Array.from(row.children).entries()){
        const button=document.createElement('button'),name=document.createElement('small');
        name.textContent=names[i];
        button.append(String(round.marks[i] || '×'),name);
        button.setAttribute('aria-label',names[i]+' '+round.marks[i]+' 分，睇落點');
        button.onclick=()=>show(i,attempt,drill);
        chip.replaceChildren(button);
      }
      if(drill){
        const now=attempt.offsets[0],then=round.offsets[drill-1];
        const delta=now && then?Math.round(distance(then))-Math.round(distance(now)):0;
        el('report').textContent=!now?'今次未落到目標':!then?'今次成功落到目標':
          delta?'比原局'+(delta>0?'近':'遠')+' '+Math.abs(delta)+' cm':'同原局一樣咁近';
      }
      show(drill?drill-1:focusStop(round.offsets),attempt,drill);
    };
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
  return {read,link,clock,margin,outcome,focusStop,advice,coach,attach};
})();
if(typeof module!=='undefined')module.exports=FiveChallenge;
