/* Browser presentation only. Queue operations and playback transitions are
   processed by the emitted CJR controller over the local webview transport. */
'use strict';
const $ = id => document.getElementById(id);
const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const time = value => {const n=Math.max(0,Math.floor(value||0));return `${Math.floor(n/60)}:${String(n%60).padStart(2,'0')}`;};
let state, repeatMode=0, contentKey='', queueKey='', pending=Promise.resolve(), selected=new Set(), pickerTracks=[], editingID=null, returnToPicker=false, lastMessage='', toastTimer;
function toast(text){$('toast').textContent=text;$('toast').hidden=false;clearTimeout(toastTimer);toastTimer=setTimeout(()=>$('toast').hidden=true,4500);}
function art(track, cls=''){return `<span class="art ${cls}">${track?.artworkURL?`<img src="${esc(track.artworkURL)}" alt="" loading="lazy">`:'♫'}</span>`;}
async function request(code=0,value=0,body={}){
  const hosted=window.SaltHosted;
  const headers=hosted?hosted.headers():{};
  const response=await fetch(code===0?'/state':`/action/${code}/${value}`,code===0?{headers}:{method:'POST',headers:{...headers,'Content-Type':'application/json'},body:JSON.stringify(body)});
  if(response.status===401&&hosted){location.assign('/login');return;}
  if(!response.ok){const error=await response.json().catch(()=>({}));throw new Error(error.error||'SaltPlayer could not process that request.');}
  const data=await response.json();if(data.error||data.state?.error)throw new Error(data.error||data.state.error);
  if(hosted)hosted.decorate(data);
  repeatMode=data.repeatMode;render(data.state);if(hosted)hosted.apply(data,(c,v=0,b={})=>action(c,v,b));return data.state;
}
function importMusic(){if(window.SaltHosted)window.SaltHosted.pick();else action(30,0,{op:'import'});}
window.addEventListener('salt-message',e=>toast(e.detail));
function action(code,value=0,body={}){pending=pending.then(()=>request(code,value,body)).catch(e=>toast(e.message));return pending;}
function browse(page,scope=''){selected.clear();$('search').value='';return action(20,page,{op:'browse',scope});}
function current(){return state?.allTracks.find(t=>t.id===state.queue[state.position]);}
function trackTable(tracks){
  if(!tracks.length)return `<div class="empty"><div class="empty-symbol">♫</div><h2>${state.search?'No songs found':'A little quiet in here'}</h2><p>${state.search?'Try another title, artist or album.':'Bring your favorite music together. Import audio files or a folder from your Mac.'}</p>${state.search?'':'<button class="primary" data-import>＋ Import music</button>'}</div>`;
  return `<table class="song-table"><thead><tr><th class="number">#</th><th>SONG / ARTIST</th><th class="album">ALBUM</th><th class="length">TIME</th><th class="actions"><span class="sr-label">ACTIONS</span></th></tr></thead><tbody>${tracks.map((t,i)=>`<tr data-track="${t.id}"><td class="number"><input class="track-select" type="checkbox" data-select="${t.id}" aria-label="Select ${esc(t.title)}" ${selected.has(t.id)?'checked':''}></td><td><button class="track-button" data-play="${i}">${art(t)}<span><strong>${esc(t.title)}</strong><small>${esc(t.artist)}</small></span></button></td><td class="album">${esc(t.album)}</td><td class="length">${time(t.duration)}</td><td class="actions"><button class="row-action" data-next="${t.id}" title="Play next" aria-label="Play ${esc(t.title)} next">↳</button><button class="row-action" data-add="${t.id}" title="Add to playlist" aria-label="Add ${esc(t.title)} to playlist">＋</button>${state.page===3&&state.scope?`<button class="row-action" data-remove="${t.id}" title="Remove from playlist" aria-label="Remove from playlist">−</button>`:''}</td></tr>`).join('')}</tbody></table>`;
}
function groups(field){const result=new Map();for(const t of state.tracks){const name=t[field]||'Unknown';if(!result.has(name))result.set(name,[]);result.get(name).push(t);}return [...result].sort((a,b)=>a[0].localeCompare(b[0]));}
function renderContent(){
  const names=['Songs','Albums','Artists','Playlists','Import music'];
  const subtitles=['Your whole collection, together.','Every record has a story.','The people behind your sound.','Good songs belong together.','Make room for your favorites.'];
  const playlist=state.playlists.find(p=>String(p.id)===state.scope);
  const title=state.scope?(state.page===3?playlist?.name||'Playlist':state.scope):names[state.page];
  $('breadcrumb').textContent=names[state.page];$('page-title').textContent=title;
  $('library-hero').hidden=state.page!==0||!!state.scope||!!state.search;
  $('page-subtitle').textContent=subtitles[state.page];$('new-playlist').hidden=state.page!==3;
  $('song-count').textContent=state.allTracks.length;
  document.querySelectorAll('[data-page]').forEach(b=>{b.classList.toggle('active',Number(b.dataset.page)===state.page);b.setAttribute('aria-current',Number(b.dataset.page)===state.page?'page':'false');});
  $('toolbar').hidden=state.page===4;
  $('shuffle').hidden=state.page===4||!state.tracks.length||(state.page!==0&&!state.scope);
  $('collection-summary').textContent=`${state.tracks.length} song${state.tracks.length===1?'':'s'} · ${Math.round(state.tracks.reduce((sum,t)=>sum+t.duration,0)/60)} min`;
  let markup='';
  if(state.page===4){
    markup=`<div class="empty"><div class="empty-symbol">＋</div><h2>Your collection starts here.</h2><p>${state.hosted?'Upload music to your private library, then listen on any of your devices. Your original files stay where they are.':'Choose files or a folder. SaltPlayer keeps its own copy, so your originals stay exactly where they are.'}<br>MP3 · AAC · M4A / ALAC · FLAC · WAV · AIFF</p><button class="primary" data-import ${state.importing?'disabled':''}>${state.importing?'Importing…':state.hosted?'Upload music':'Choose music'}</button>${state.hosted?'<button class="text-button folder-upload" data-upload-folder>Upload a folder</button>':''}</div><progress class="import-progress" max="${state.importTotal||1}" value="${state.importCount}"></progress><p id="import-status">${state.importing?'Importing':'Last import'}: ${state.importCount} / ${state.importTotal}</p><pre class="import-log">${esc(state.importLog.join('\n')||'Files smaller than 1 KB, hidden folders and unsupported formats are skipped. Identical files are imported once.')}</pre>`;
  }else if((state.page===1||state.page===2)&&!state.scope){
    const field=state.page===1?'album':'artist';
    markup=`<div class="grid">${groups(field).map(([name,tracks])=>`<button class="card ${state.page===2?'artist':''}" data-scope="${esc(name)}">${art(tracks[0])}<h3>${esc(name)}</h3><p>${tracks.length} songs ${state.page===1?'· '+esc(tracks[0].albumArtist||tracks[0].artist):''}</p></button>`).join('')}</div>`;
    if(!state.tracks.length)markup=trackTable([]);
  }else if(state.page===3&&!state.scope){
    markup=state.playlists.length?`<div class="grid">${state.playlists.map(p=>`<div class="card"><button class="card" data-playlist="${p.id}">${art(state.allTracks.find(t=>t.id===p.tracks[0]))}<h3>${esc(p.name)}</h3><p>${p.tracks.length} songs</p></button><div class="card-tools"><button data-rename="${p.id}">Rename</button><button data-delete="${p.id}">Delete</button></div></div>`).join('')}</div>`:`<div class="empty"><div class="empty-symbol">☷</div><h2>A home for every mood.</h2><p>Create your first playlist, then add songs from your collection.</p><button class="primary" data-create>＋ New playlist</button></div>`;
  }else markup=(state.scope?'<button class="back" data-back>← Back to collection</button>':'')+trackTable(state.tracks);
  $('content').innerHTML=markup;updateSelection();
}
function updateSelection(){$('add-selection').hidden=!selected.size;$('add-selection').textContent=`Add ${selected.size} to playlist`;}
function render(s){
  state=s;document.documentElement.dataset.theme=s.theme;$('theme').value=s.theme;
  const key=JSON.stringify([s.page,s.scope,s.search,s.tracks,s.playlists,s.importing,s.importCount,s.importTotal,s.importLog]);
  if(key!==contentKey){contentKey=key;renderContent();}
  const t=current();
  $('now-title').textContent=t?.title||'Nothing playing yet';$('now-artist').textContent=t?.artist||'Find something you love.';
  const artKey=t?.id||0;if($('mini-art').dataset.id!==String(artKey)){
    $('mini-art').dataset.id=artKey;$('mini-art').innerHTML=t?.artworkURL?`<img src="${esc(t.artworkURL)}" alt="">`:'♫';
    $('full-art').innerHTML=$('mini-art').innerHTML;
  }
  $('full-title').textContent=t?.title||'Nothing playing';$('full-artist').textContent=t?.artist||'';$('full-info').textContent=t?`${t.album} · ${t.format}`:'';
  $('play').textContent=s.status===1?'Ⅱ':'▶';$('play').setAttribute('aria-label',s.status===1?'Pause':'Play');$('full-play').textContent=$('play').textContent;
  $('elapsed').textContent=time(s.elapsed);$('duration').textContent=time(s.duration);
  $('full-elapsed').textContent=time(s.elapsed);$('full-duration').textContent=time(s.duration);
  if(document.activeElement!==$('full-seek')){$('full-seek').max=s.duration||1;$('full-seek').value=s.elapsed;}
  if(document.activeElement!==$('seek')){$('seek').max=s.duration||1;$('seek').value=s.elapsed;}
  if(document.activeElement!==$('volume'))$('volume').value=Math.round(s.volume*100);
  $('repeat').classList.toggle('active',repeatMode!==0);$('repeat').textContent=repeatMode===2?'↻₁':'↻';$('repeat').title=['Repeat off','Repeat queue','Repeat track'][repeatMode];
  $('format-tag').textContent=t?.format||'LOCAL';
  if(s.hosted)$('import').textContent='＋ Upload music';
  document.querySelectorAll('tr[data-track]').forEach(row=>row.classList.toggle('playing',Number(row.dataset.track)===t?.id));
  const qKey=JSON.stringify([s.queue,s.position,s.allTracks.map(t=>[t.id,t.title])]);
  if(qKey!==queueKey){queueKey=qKey;$('queue-content').innerHTML=s.queue.length?s.queue.map((id,i)=>{const song=s.allTracks.find(t=>t.id===id);return `<div class="queue-item ${i===s.position?'active':''}"><button data-queue-play="${i}">${esc(song?.title||'Unavailable track')}<small>${esc(song?.artist||'')}</small></button><button class="icon" data-queue-remove="${i}" aria-label="Remove queue entry">×</button></div>`;}).join(''):'<p>Your queue is empty. Pick a song to begin.</p>';}
  if(lastMessage!==s.message){if(lastMessage)toast(s.message);lastMessage=s.message;}
}
function showEditor(id=null){editingID=id;const p=state.playlists.find(p=>p.id===id);$('editor-title').textContent=p?'Rename playlist':'New playlist';$('playlist-name').value=p?.name||'';$('editor-error').textContent='';$('editor').showModal();$('playlist-name').focus();}
function showPicker(ids){pickerTracks=ids;$('playlist-options').innerHTML=state.playlists.map(p=>`<button class="playlist-option" data-picker="${p.id}">${esc(p.name)} <small>· ${p.tracks.length} songs</small></button>`).join('')||'<p>No playlists yet. Create one below.</p>';$('playlist-picker').showModal();}
document.addEventListener('click',e=>{
  const b=e.target.closest('button');if(!b)return;
  if(b.dataset.page!==undefined){browse(Number(b.dataset.page));$('sidebar').classList.remove('open');}
  if(b.dataset.action!==undefined)action(Number(b.dataset.action));
  if(b.dataset.play!==undefined)action(1,Number(b.dataset.play));
  if(b.dataset.next!==undefined)action(7,Number(b.dataset.next));
  if(b.dataset.scope!==undefined)browse(state.page,b.dataset.scope);
  if(b.dataset.playlist!==undefined)browse(3,b.dataset.playlist);
  if(b.dataset.back!==undefined)browse(state.page);
  if(b.dataset.import!==undefined)importMusic();
  if(b.dataset.create!==undefined)showEditor();
  if(b.dataset.rename!==undefined)showEditor(Number(b.dataset.rename));
  if(b.dataset.delete!==undefined&&confirm('Delete this playlist? Your music files will be kept.'))action(30,0,{op:'deletePlaylist',id:Number(b.dataset.delete)});
  if(b.dataset.add!==undefined)showPicker([Number(b.dataset.add)]);
  if(b.dataset.remove!==undefined&&confirm('Remove this song from the playlist?'))action(30,0,{op:'removeFromPlaylist',id:Number(state.scope),tracks:[Number(b.dataset.remove)]});
  if(b.dataset.picker!==undefined){action(30,0,{op:'addToPlaylist',id:Number(b.dataset.picker),tracks:pickerTracks});$('playlist-picker').close();selected.clear();updateSelection();}
  if(b.dataset.queuePlay!==undefined)action(12,Number(b.dataset.queuePlay));
  if(b.dataset.queueRemove!==undefined)action(8,Number(b.dataset.queueRemove));
  if(b.dataset.close!==undefined)b.closest('dialog').close();
});
$('content').addEventListener('change',e=>{if(e.target.dataset.select){const id=Number(e.target.dataset.select);e.target.checked?selected.add(id):selected.delete(id);updateSelection();}});
$('editor-form').addEventListener('submit',async e=>{e.preventDefault();const name=$('playlist-name').value.trim();if(!name){$('editor-error').textContent='Please enter a playlist name.';return;}await action(30,0,{op:editingID?'renamePlaylist':'createPlaylist',id:editingID,name});$('editor').close();if(returnToPicker){returnToPicker=false;showPicker(pickerTracks);}});
$('picker-new').onclick=()=>{returnToPicker=true;$('playlist-picker').close();showEditor();};
$('new-playlist').onclick=()=>showEditor();$('add-selection').onclick=()=>showPicker([...selected]);
$('import').onclick=()=>importMusic();
$('shuffle').onclick=async()=>{await action(1,0);await action(10);};
$('repeat').onclick=()=>action(11);
$('seek').onchange=e=>action(5,Math.floor(Number(e.target.value)));
$('full-seek').onchange=e=>action(5,Math.floor(Number(e.target.value)));
$('volume').onchange=e=>action(6,Number(e.target.value));
$('theme').onchange=e=>action(30,0,{op:'theme',theme:e.target.value});
$('queue-toggle').onclick=()=>$('queue-panel').hidden=!$('queue-panel').hidden;
$('queue-close').onclick=()=>$('queue-panel').hidden=true;$('clear-queue').onclick=()=>action(9);
$('expand-player').onclick=()=>{if(current())$('full-player').showModal();};
$('menu').onclick=()=>$('sidebar').classList.toggle('open');
$('quit').onclick=()=>{if(window.SaltHosted){window.SaltHosted.logout();return;}if(confirm('Close SaltPlayer and stop playback?')){action(99);toast('SaltPlayer closed. You can close this tab.');}};
let searchTimer;$('search').oninput=e=>{clearTimeout(searchTimer);searchTimer=setTimeout(()=>action(30,0,{op:'search',query:e.target.value}),200);};
document.addEventListener('keydown',e=>{if((e.metaKey||e.ctrlKey)&&e.key==='k'){e.preventDefault();$('search').focus();}if(e.code==='Space'&&!['INPUT','SELECT','TEXTAREA','BUTTON'].includes(document.activeElement.tagName)&&!document.querySelector('dialog[open]')){e.preventDefault();action(2);}});
async function poll(){try{await pending;await request();}catch(e){toast(e.message);}setTimeout(poll,1000);}poll();
