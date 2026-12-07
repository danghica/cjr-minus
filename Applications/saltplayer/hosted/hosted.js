/* Browser audio and uploads for the hosted edition. The CJR controller decides
   track selection and queue transitions; audio.play() success is acknowledged. */
'use strict';
window.SaltHosted = (()=>{
  let csrf='', media=null, generation=-1, notify=null, initialized=false, uploading=false, count=0,total=0, log=[];
  const playerID=sessionStorage.saltPlayerID||(sessionStorage.saltPlayerID=crypto.randomUUID());
  const files=document.createElement('input');files.type='file';files.multiple=true;files.hidden=true;files.accept='.mp3,.aac,.m4a,.flac,.wav,.aif,.aiff';document.body.append(files);
  const folder=document.createElement('input');folder.type='file';folder.multiple=true;folder.hidden=true;folder.webkitdirectory=true;document.body.append(folder);
  const headers=()=>({'X-CSRF-Token':csrf,'X-Player-ID':playerID});
  async function upload(input){
    if(uploading)return;
    uploading=true;count=0;total=input.files.length;log=[];
    for(const file of input.files){
      const relative=file.webkitRelativePath||file.name;
      if(relative.split('/').some(p=>p.startsWith('.'))){log.push(`${file.name}: hidden file skipped`);count++;continue;}
      try{
        const response=await fetch('/upload',{method:'POST',headers:{...headers(),'Content-Type':'application/octet-stream','X-Filename':encodeURIComponent(file.name),'X-Album-Folder':encodeURIComponent(relative.includes('/')?relative.split('/').slice(-2,-1)[0]:'Uploads')},body:file});
        const data=await response.json();if(!response.ok)throw new Error(data.error||'Upload failed');
        log.push(data.duplicate?`${file.name}: already uploaded`:`Uploaded ${data.track.title}`);
      }catch(error){log.push(`${file.name}: ${error.message}`);}
      count++;
    }
    uploading=false;input.value='';
    if(notify)notify(0);
  }
  files.onchange=()=>upload(files);folder.onchange=()=>upload(folder);
  document.addEventListener('click',event=>{if(event.target.closest('[data-upload-folder]'))folder.click();});
  function decorate(envelope){
    csrf=envelope.state.csrf;
    const s=envelope.state;
    s.elapsed=media?.currentTime||0;s.duration=Number.isFinite(media?.duration)?media.duration:0;s.volume=media?.volume??.75;
    if(total){s.importing=uploading;s.importCount=count;s.importTotal=total;s.importLog=log;}
    return envelope;
  }
  async function apply(envelope,send){
    notify=send;
    const instruction=envelope.media;if(!instruction)return;
    const gen=instruction.generation;
    if(!initialized){initialized=true;if(instruction.command==='none'&&envelope.state.status!==0){send(14,gen);return;}}
    switch(instruction.command){
      case 'play':{
        if(media){media.onended=null;media.onerror=null;media.pause();}
        const audio=new Audio(`/audio/${instruction.value}`);media=audio;generation=gen;
        audio.preload='metadata';audio.volume=Number(localStorage.saltVolume||.75);
        audio.onended=()=>{if(media===audio)send(15,gen);};
        audio.onerror=()=>{if(media===audio){send(14,gen);window.dispatchEvent(new CustomEvent('salt-message',{detail:'This track could not be played. Try another song.'}));}};
        try{await audio.play();if(media===audio)send(13,gen);}
        catch(error){if(media===audio){send(14,gen);window.dispatchEvent(new CustomEvent('salt-message',{detail:'Press Play to allow audio in this browser.'}));}}
        break;
      }
      case 'resume':
        if(media){try{await media.play();send(13,gen);}catch(error){send(14,gen);}}break;
      case 'pause':media?.pause();break;
      case 'stop':if(media){media.onended=null;media.onerror=null;media.pause();media=null;}break;
      case 'seek':if(media)media.currentTime=Math.max(0,Math.min(media.duration||0,instruction.value));break;
      case 'volume':if(media)media.volume=instruction.value/100;localStorage.saltVolume=instruction.value/100;break;
    }
  }
  async function logout(){
    media?.pause();
    const response=await fetch('/logout',{method:'POST',headers:headers()});
    if(response.ok)location.assign('/login');
  }
  return {headers,decorate,apply,pick:()=>{if(!uploading)files.click();},logout};
})();
