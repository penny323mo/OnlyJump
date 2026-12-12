// Render only in the paused replay dialog. The 8-second rolling buffer is
// skeletal data in Godot. No screen recording, network or microphone access.
window.OnlyJumpReel=(()=>{
  const panel=el('filmPanel'), preview=el('filmPreview'), pick=el('filmPick');
  const slow=el('filmSlow'), cinema=el('filmCinema'), progress=el('filmProgress');
  const status=el('filmStatus'), play=el('filmPlay'), make=el('filmExport'), download=el('filmDownload');
  const formats=['video/mp4;codecs=avc1.42E01F','video/mp4','video/webm;codecs=vp8','video/webm'];
  const mime=preview.captureStream && window.MediaRecorder && formats.find(type=>MediaRecorder.isTypeSupported(type));
  const help=mime?'直屏短片 · 無聲 · 只喺本機製作':'此瀏覽器支援重播，未能輸出影片';
  let ctx,recorder,url,previous=-1;
  const lock=busy=>{
    for(const control of [pick,slow,cinema,play]) control.disabled=busy;
    make.disabled=busy || !mime;
  };
  function release(){
    if(url) URL.revokeObjectURL(url);
    url=null;
    download.hidden=true;
    download.removeAttribute('href');
  }
  function restart(){
    release();
    previous=-1;
    progress.value=0;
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
    el('openFilm').focus({preventScroll:true});
    // Release mobile canvas memory while the game is running.
    preview.width=1;
    preview.height=1;
    ctx=null;
  }
  el('openFilm').onclick=()=>{
    if(!['paused','won'].includes(mode))return;
    preview.width=540;
    preview.height=960;
    ctx=preview.getContext('2d',{alpha:false});
    panel.showModal();
    lock(false);
    restart();
  };
  el('filmClose').onclick=leave;
  panel.oncancel=e=>{e.preventDefault();leave()};
  document.addEventListener('visibilitychange',()=>{if(document.hidden)leave()});
  window.addEventListener('pagehide',leave);
  canvas.addEventListener('webglcontextlost',leave,true);
  play.onclick=restart;
  pick.onchange=slow.onchange=cinema.onchange=restart;
  make.onclick=()=>{
    if(!mime || recorder)return;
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
        status.textContent='影片完成 · 540 × 960 · '+(blob.size/1048576).toFixed(1)+' MB';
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
    ready(ready,moment){
      el('openFilm').hidden=!ready;
      el('openFilm').textContent='▶ '+(moment||'精彩重播');
      el('filmMoment').hidden=!moment;
      el('filmMoment').textContent=moment||'精彩一刻';
      pick.value=moment?'highlight':'recent';
    },
    draw(time,duration,title){
      if(!panel.open || !ctx || previous===time || duration<=0)return;
      previous=time;
      const w=preview.width,h=preview.height;
      const scale=Math.max(w/canvas.width,h/canvas.height);
      const sw=w/scale,sh=h/scale;
      ctx.drawImage(canvas,(canvas.width-sw)/2,(canvas.height-sh)/2,sw,sh,0,0,w,h);
      const fade=ctx.createLinearGradient(0,h-190,0,h);
      fade.addColorStop(0,'#071b2b00');fade.addColorStop(1,'#071b2be8');
      ctx.fillStyle=fade;
      ctx.fillRect(0,h-190,w,190);
      ctx.fillStyle='#ffce68';ctx.font='italic 900 27px system-ui';
      ctx.fillText('ONLYJUMP.',29,h-85);
      ctx.fillStyle='#fff5da';ctx.font='800 35px system-ui';
      ctx.fillText(title,29,h-39);
      ctx.fillStyle='#a1f8db';
      ctx.fillRect(0,h-8,w*time/duration,8);
      progress.value=time/duration;
      if(time>=duration && recorder?.state==='recording')recorder.stop();
    }
  };
})();
