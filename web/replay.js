// Render only in the paused replay dialog. The 8-second rolling buffer is
// skeletal data in Godot. No screen recording, network or microphone access.
window.OnlyJumpReel=(()=>{
  const panel=el('filmPanel'), preview=el('filmPreview'), pick=el('filmPick');
  const slow=el('filmSlow'), cinema=el('filmCinema'), progress=el('filmProgress');
  const status=el('filmStatus'), play=el('filmPlay'), make=el('filmExport'), download=el('filmDownload');
  const formats=['video/mp4;codecs=avc1.42E01F','video/mp4','video/webm;codecs=vp8','video/webm'];
  const mime=preview.captureStream && window.MediaRecorder && formats.find(type=>MediaRecorder.isTypeSupported(type));
  let ctx,recorder,url,previous=-1,returnTo,availableMask=-1;
  let wide=false,featured=false,ordinaryCinema=cinema.checked,finishReady=false;
  let primary='recent',photo=false,photoSide=false,serial=0;
  const photoOption=new Option('古董相機留影','postcard');
  const summitOption=new Option('登頂留影','summit');
  let summitLabel='';
  const finishOption=new Option('尾班飛船衝線','finish');
  const stampButtons=flightStops.map(({entry})=>{
    const button=document.createElement('button');
    button.dataset.stamp=entry.dataset.bit;
    button.setAttribute('aria-label','重播'+entry.dataset.name);
    button.hidden=true;
    button.onclick=()=>open(button,'stamp-'+button.dataset.stamp);
    entry.append(button);
    return button;
  });
  const lock=busy=>{
    for(const control of [pick,slow,cinema,play]) control.disabled=busy;
    make.disabled=busy || !mime;
  };
  function release(){
    serial++;
    if(url) URL.revokeObjectURL(url);
    url=null;
    download.hidden=true;
    download.removeAttribute('href');
  }
  function frameSize(){
    // Choose a frame at entry, never reallocating during a recording.
    // Remember the normal reel's camera independently of phone orientation.
    const next=pick.value.startsWith('stamp-') || pick.value==='finish';
    if(next!==featured){
      if(next)ordinaryCinema=cinema.checked;
      cinema.checked=next?false:ordinaryCinema;
      featured=next;
    }
    wide=featured && innerWidth>innerHeight;
    panel.toggleAttribute('data-wide',wide);
    const summit=pick.value==='summit';
    photo=summit || pick.value==='postcard';
    panel.toggleAttribute('data-photo',photo);
    slow.parentElement.hidden=cinema.parentElement.hidden=progress.hidden=make.hidden=photo;
    el('filmTitle').textContent=summit?'登頂留影':photo?'天台明信片':'精彩重播';
    play.textContent=photo?'換個角度':'再播';
    download.textContent=photo?'儲存相片 ↓':'儲存影片 ↓';
    preview.width=photo?640:wide?960:540;
    preview.height=photo?800:wide?540:960;
    preview.setAttribute('aria-label',summit?summitLabel+'留影':photo?'古董相機留影':wide?'橫屏重播':'直屏重播');
    make.textContent=wide?'製作橫屏片':'製作直屏片';
    ctx=preview.getContext('2d',{alpha:false});
  }
  function printFrame(clock){
    const summit=pick.value==='summit',stop=summit?24:10;
    const ink='#102e39',red=summit?'#ac431f':'#ca4231',teal='#187369',cream='#fff6e5';
    const label=summit?summitLabel:'古董相機留影';
    function block(fill,x,y,w,h){ctx.fillStyle=fill;ctx.fillRect(x,y,w,h)}
    function type(text,font,colour,x,y){
      ctx.fillStyle=colour;
      ctx.font=font;
      ctx.fillText(text,x,y);
    }
    block(cream,0,0,640,800);
    const side=Math.min(canvas.width,canvas.height);
    ctx.drawImage(canvas,(canvas.width-side)/2,(canvas.height-side)/2,side,side,22,22,596,596);
    // The footer is ink on paper. Keep lettering and perforations off the jump.
    for(let i=0;i<28;i++){
      ctx.save();ctx.translate(31+i*21,632);ctx.transform(1,0,-.72,1,0,0);
      block(i%2?teal:summit?'#ffb331':red,0,0,12,7);
      ctx.restore();
    }
    type('ONLYJUMP','italic 800 64px BarlowPoster, sans-serif',ink,24,710);
    type('失物天台   /   '+label,'bold 22px system-ui',ink,29,758);
    ctx.save();
    ctx.translate(524,713);ctx.rotate(-.125);
    ctx.strokeStyle=red;
    for(const radius of [66,60]){
      ctx.lineWidth=radius===66?3:1.5;
      ctx.beginPath();ctx.arc(0,0,radius,0,Math.PI*2);ctx.stroke();
    }
    ctx.textAlign='center';
    type(summit?'SUMMIT':'AIR MAIL','800 14px system-ui',red,0,-30);
    block(red,-50,-22,100,2);block(red,-50,21,100,2);
    ctx.font=summit?'bold 22px monospace':'bold 30px monospace';
    ctx.fillText(clock,0,summit?8:11,107);
    type('STOP  '+stop,'800 14px system-ui',red,0,40);
    ctx.restore();
    const id=serial;
    function ready(blob){
      if(id!==serial || !photo || !panel.open)return;
      if(!blob){status.textContent='未能製作相片，可以換個角度再試。';return}
      url=URL.createObjectURL(blob);
      download.href=url;
      download.download='OnlyJump-'+stop+'-'+Date.now()+'.png';
      download.hidden=false;
      status.textContent=(summit?label:'第 10 站')+' · '+clock+'　今局限定，重開前記得儲存。';
    }
    try{preview.toBlob(ready,'image/png')}catch{ready(null)}
  }
  function restart(){
    release();
    previous=-1;
    progress.value=0;
    if(photo){
      status.textContent='正在沖印相片…';
      send('film',pick.value,1,photoSide);
      return;
    }
    const help=mime?(wide?'橫屏':'直屏')+'短片 · 無聲 · 只喺本機製作':'此瀏覽器支援重播，未能輸出影片';
    status.textContent=recorder?'製作中，請保持畫面開啟…':help;
    send('film',pick.value,slow.checked ? .5 : 1,cinema.checked);
  }
  function stop(){
    const current=recorder;
    recorder=null;
    if(current){
      if(current.state!=='inactive') current.stop();
      for(const track of current.stream.getTracks())track.stop();
    }
    release();
    lock(false);
  }
  function leave(){
    if(!panel.open)return;
    stop();
    panel.close();
    send('film_close');
    if(featured)cinema.checked=ordinaryCinema;
    featured=wide=photo=false;
    returnTo.focus({preventScroll:true});
    // Release mobile canvas memory while the game is running.
    preview.width=1;
    preview.height=1;
    ctx=null;
  }
  function open(source,value){
    if(!['paused','won'].includes(mode))return;
    returnTo=source;
    pick.value=value;
    photoSide=false;
    frameSize();
    panel.showModal();
    lock(false);
    restart();
  }
  el('openFilm').onclick=()=>open(el('openFilm'),primary);
  el('summitPhoto').onclick=()=>open(el('summitPhoto'),'summit');
  el('filmClose').onclick=leave;
  panel.oncancel=e=>{e.preventDefault();leave()};
  document.addEventListener('visibilitychange',()=>{if(document.hidden)leave()});
  window.addEventListener('pagehide',leave);
  play.onclick=()=>{
    if(photo)photoSide=!photoSide;
    restart();
  };
  pick.onchange=()=>{frameSize();restart()};
  slow.onchange=cinema.onchange=restart;
  make.onclick=()=>{
    if(photo || !mime || recorder)return;
    let stream;
    try{
      stream=preview.captureStream(30);
      const current=new MediaRecorder(stream,{mimeType:mime,videoBitsPerSecond:2400000});
      recorder=current;
      const chunks=[];
      current.ondataavailable=e=>{if(e.data.size)chunks.push(e.data)};
      current.onerror=()=>{
        if(recorder!==current)return;
        stop();
        status.textContent='未能輸出，仍可重播。';
      };
      current.onstop=()=>{
        for(const track of stream.getTracks())track.stop();
        if(recorder!==current || !panel.open)return;
        recorder=null;
        lock(false);
        if(!chunks.length){status.textContent='未能輸出，請再試。';return}
        const type=current.mimeType || chunks[0].type || mime;
        const blob=new Blob(chunks,{type});
        url=URL.createObjectURL(blob);
        download.href=url;
        download.download='OnlyJump-'+Date.now()+(type.includes('mp4')?'.mp4':'.webm');
        download.hidden=false;
        status.textContent='影片完成 · '+preview.width+' × '+preview.height+' · '+(blob.size/1048576).toFixed(1)+' MB';
      };
      lock(true);
      restart();
      current.start();
    } catch {
      stop();
      stream?.getTracks().forEach(t=>t.stop());
      status.textContent='此裝置暫時未能輸出影片。';
    }
  };
  return {
    leave,
    summit(label){
      summitLabel=label;
      el('summitPhoto').hidden=!label;
      if(label && !summitOption.parentElement)pick.add(summitOption);
      if(!label)summitOption.remove();
    },
    ready(ready,moment,available,finish=false,shot=0){
      if(panel.open)return;
      if(finish!==finishReady){
        finishReady=finish;
        if(finish)pick.add(finishOption);
        else finishOption.remove();
      }
      if(shot && !photoOption.parentElement)pick.add(photoOption);
      if(!shot && photoOption.parentElement)photoOption.remove();
      const portrait=shot===2 && !finish;
      el('openFilm').hidden=!ready && !shot;
      el('openFilm').textContent=portrait?'▣ 古董相機留影':'▶ '+(finish?'衝線重播':moment||'精彩重播');
      el('filmMoment').hidden=!moment;
      el('filmMoment').textContent=moment||'精彩一刻';
      if(availableMask!==available){
        availableMask=available;
        for(const option of pick.querySelectorAll('option[data-stamp]'))option.remove();
        for(const button of stampButtons){
          const bit=button.dataset.stamp;
          button.hidden=!(available&Number(bit));
          if(button.hidden)continue;
          const option=new Option(button.parentElement.dataset.name,'stamp-'+bit);
          option.dataset.stamp=bit;
          pick.add(option);
        }
      }
      primary=finish?'finish':portrait?'postcard':moment?'highlight':'recent';
      pick.value=primary;
    },
    draw(time,duration,title,still=false){
      if(!panel.open || !ctx || previous===time || still!==photo || (!photo && duration<=0))return;
      previous=time;
      if(photo){printFrame(title);return}
      const w=preview.width,h=preview.height;
      const scale=wide?Math.min(w/canvas.width,h/canvas.height):Math.max(w/canvas.width,h/canvas.height);
      const dw=canvas.width*scale,dh=canvas.height*scale;
      if(wide){ctx.fillStyle='#061623';ctx.fillRect(0,0,w,h)}
      ctx.drawImage(canvas,(w-dw)/2,(h-dh)/2,dw,dh);
      const band=wide?114:190;
      const fade=ctx.createLinearGradient(0,h-band,0,h);
      fade.addColorStop(0,'#071b2b00');fade.addColorStop(1,'#071b2be8');
      ctx.fillStyle=fade;
      ctx.fillRect(0,h-band,w,band);
      ctx.fillStyle='#ffce68';ctx.font='italic 900 27px system-ui';
      ctx.fillText('ONLYJUMP.',29,h-(wide?39:85));
      ctx.fillStyle='#fff5da';ctx.font='800 35px system-ui';
      ctx.fillText(title,wide?212:29,h-39,wide?720:482);
      ctx.fillStyle='#a1f8db';
      ctx.fillRect(0,h-8,w*time/duration,8);
      progress.value=time/duration;
      if(time>=duration && recorder?.state==='recording')recorder.stop();
    }
  };
})();
