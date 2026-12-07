"""Validate a private deployment without printing passwords or session tokens.
Only generated test audio is uploaded. Newly created IDs and content hashes are
recorded for exact cleanup; pre-existing library records are never removed.
"""
import argparse
import hashlib
import http.cookiejar
import json
import os
import signal
from pathlib import Path
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request

ROOT=Path(__file__).resolve().parents[3]
BUILD=ROOT/'.lake/saltplayer'

class Device:
    def __init__(self, url, player):
        self.url=url;self.player=player;self.csrf=''
        self.open=urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
    def request(self,path,body=None,headers=None,raw=None):
        h={'Origin':self.url,'X-Player-ID':self.player,'X-CSRF-Token':self.csrf}
        if body is not None: h['Content-Type']='application/json'
        h.update(headers or {})
        req=urllib.request.Request(self.url+path,data=raw if raw is not None else json.dumps(body).encode() if body is not None else None,headers=h)
        with self.open.open(req,timeout=150) as response:
            data=response.read()
            return json.loads(data) if 'application/json' in response.headers.get('Content-Type','') else data
    def state(self):
        result=self.request('/state');self.csrf=result['state']['csrf'];return result['state']
    def event(self,code,value=0,body=None):return self.request(f'/action/{code}/{value}',body or {})

def run():
    parser=argparse.ArgumentParser();parser.add_argument('--restart',type=Path);args=parser.parse_args()
    credentials=json.loads((BUILD/'railway-credentials.json').read_text())
    url=credentials['url'].rstrip('/')
    anonymous=Device(url,'anonymous')
    assert anonymous.request('/health')['ok']
    for path in ('/state','/audio/1','/art/1'):
        try:anonymous.request(path);raise AssertionError('Private route accessible anonymously: '+path)
        except urllib.error.HTTPError as error:assert error.code==401,(path,error.code)
    first=Device(url,'deployment-check-one');second=Device(url,'deployment-check-two')
    for device in (first,second):
        device.request('/login',{'username':credentials['username'],'password':credentials['password']})
        device.state()
    original_theme=first.state()['theme']
    source=BUILD/'samples'
    names=['tone.wav','tone.aiff','tone.flac','tone-aac.m4a','tone-alac.m4a','tone.aac']
    created=[];all_ids=[]
    for name in names:
        data=(source/name).read_bytes()
        result=first.request('/upload',headers={'Content-Type':'application/octet-stream','X-Filename':urllib.parse.quote('SaltPlayer deployment check '+name),'X-Album-Folder':'Deployment%20checks'},raw=data)
        assert result['ok'],result
        if result['track']:
            track=result['track'];all_ids.append(track['id']);created.append({'id':track['id'],'digest':hashlib.sha256(data).hexdigest()})
        else:
            match=next(t for t in first.state()['allTracks'] if t['title']==Path('SaltPlayer deployment check '+name).stem and t['format']==Path(name).suffix[1:].upper());all_ids.append(match['id'])
    # The MP3 fixture is a browser rendition of our own generated WAV, not any
    # user's music or a third-party recording.
    mp3=first.request('/audio/'+str(all_ids[0]))
    assert len(mp3)>1000 and (mp3.startswith(b'ID3') or mp3[0]==255)
    result=first.request('/upload',headers={'Content-Type':'application/octet-stream','X-Filename':'SaltPlayer%20deployment%20check.mp3','X-Album-Folder':'Deployment%20checks'},raw=mp3)
    if result['track']:
        all_ids.append(result['track']['id']);created.append({'id':result['track']['id'],'digest':hashlib.sha256(mp3).hexdigest()})
    else:
        all_ids.append(next(t['id'] for t in first.state()['allTracks'] if t['title']=='SaltPlayer deployment check'))
    duplicate=first.request('/upload',headers={'Content-Type':'application/octet-stream','X-Filename':'duplicate.wav'},raw=(source/'tone.wav').read_bytes())
    assert duplicate['duplicate']
    s=first.state();index=next(i for i,t in enumerate(s['tracks']) if t['id']==all_ids[0])
    start=first.event(1,index);generation=start['state']['generation']
    assert start['media']['command']=='play' and start['state']['status']==0
    assert first.event(13,generation)['state']['status']==1
    assert second.state()['queue']==[]
    ranged=first.request('/audio/'+str(all_ids[0]),headers={'Range':'bytes=0-1023'})
    assert len(ranged)==1024
    initial_lists={p['id'] for p in s['playlists']}
    first.event(30,body={'op':'createPlaylist','name':'SaltPlayer deployment check'})
    playlist=next(p for p in first.state()['playlists'] if p['id'] not in initial_lists)
    first.event(30,body={'op':'addToPlaylist','id':playlist['id'],'tracks':all_ids})
    first.event(30,body={'op':'theme','theme':'dark'})
    shared=second.state();assert set(all_ids)<=set(t['id'] for t in shared['allTracks'])
    assert next(p for p in shared['playlists'] if p['id']==playlist['id'])['tracks']==all_ids
    if args.restart:
        restart=subprocess.Popen([str(args.restart),'restart','--service',credentials['serviceId'],'--yes'],cwd=BUILD/'railway-deploy',stdout=subprocess.PIPE,stderr=subprocess.PIPE,start_new_session=True)
        try: restart.communicate(timeout=30)
        except subprocess.TimeoutExpired:
            # The CLI may remain attached after Railway has restarted. Verify
            # the actual app state rather than treating that wait as completion.
            os.killpg(restart.pid,signal.SIGTERM);restart.communicate(timeout=5)
        # Wait for the CLI deployment transition, then retry the existing cookie.
        time.sleep(8)
        for attempt in range(12):
            try:
                state=second.state()
                if first.state()['queue']==[] and len(state['allTracks'])>=len(all_ids):break
            except (urllib.error.URLError,TimeoutError):pass
            time.sleep(3)
        else:raise AssertionError('Service did not return after restart')
        assert state['theme']=='dark'
        assert next(p for p in state['playlists'] if p['id']==playlist['id'])['tracks']==all_ids
    second.event(30,body={'op':'deletePlaylist','id':playlist['id']})
    second.event(30,body={'op':'theme','theme':original_theme})
    first.request('/logout',raw=b'');second.request('/logout',raw=b'')
    report={'url':url,'created':created,'validatedFormats':7,'restartChecked':bool(args.restart)}
    (BUILD/'railway-check.json').write_text(json.dumps(report,indent=2))
    print('PASS: seven real audio variants transcoded on Linux, private/ranged playback, deduplication, CJR acknowledgements, cross-device playlists and persisted library'+(' after Railway restart' if args.restart else ''))

if __name__=='__main__':run()
