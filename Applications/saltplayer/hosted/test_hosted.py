"""Auth, private media, cross-device persistence and actual CJR adapter tests.
Codec/transcoding validation is separately exercised against the deployed Linux
service with ffmpeg. These tests do not substitute a Python queue controller.
"""
import json
import os
from pathlib import Path
import sqlite3
import tempfile

from fastapi.testclient import TestClient
from app import create_app

ROOT = Path(__file__).resolve().parents[3]
BUILD = ROOT/'.lake/saltplayer'


def run():
    native = json.loads((BUILD/'environment.json').read_text())
    os.environ.update({k:v for k,v in native.items() if k in ('DYLD_LIBRARY_PATH','CANGJIE_HOME')})
    with tempfile.TemporaryDirectory(prefix='saltplayer-hosted-') as tmp:
        home=Path(tmp)
        app=create_app(home, BUILD/'cloud-controller', 'a-private-test-password', False)
        (home/'Playback/one.mp3').write_bytes(b'test-media-range-content')
        (home/'Artwork/one.png').write_bytes(b'\x89PNG\r\n\x1a\nfixture')
        con=sqlite3.connect(home/'library.sqlite')
        for i in (1,2):
            track={'id':i,'title':f'Test song {i}','artist':'Test Artist','album':'Private Album','albumArtist':'Test Artist','number':i,'disc':1,'duration':2,'format':'MP3','size':24,'artworkURL':f'/art/{i}'}
            con.execute('INSERT INTO tracks VALUES(?,?,?,?,?,?)',(i,str(i),'Music/original.mp3','Playback/one.mp3','Artwork/one.png',json.dumps(track)))
        con.commit();con.close()
        with TestClient(app) as first, TestClient(app) as second, TestClient(app) as anonymous:
            first.headers['Origin']='http://testserver';second.headers['Origin']='http://testserver';anonymous.headers['Origin']='http://testserver'
            for path in ('/state','/audio/1','/art/1'):
                assert anonymous.get(path).status_code==401,path
            assert anonymous.post('/upload',content=b'private',headers={'Content-Type':'application/octet-stream','X-Filename':'x.mp3'}).status_code==401
            assert anonymous.get('/',follow_redirects=False).status_code==303
            assert first.post('/login',json={'username':'owner','password':'incorrect'}).status_code==401
            response=first.post('/login',json={'username':'owner','password':'a-private-test-password'})
            assert response.status_code==200 and 'HttpOnly' in response.headers['set-cookie']
            second.post('/login',json={'username':'owner','password':'a-private-test-password'}).raise_for_status()
            s=first.get('/state').json()['state'];first.headers['X-CSRF-Token']=s['csrf'];first.headers['X-Player-ID']='first-tab'
            second.headers['X-CSRF-Token']=second.get('/state').json()['state']['csrf'];second.headers['X-Player-ID']='second-tab'
            def event(code,value=0,body=None):
                r=first.post(f'/action/{code}/{value}',json=body or {});r.raise_for_status();return r.json()
            assert first.post('/action/30/0',json={'op':'theme','theme':'dark'},headers={'X-CSRF-Token':'wrong'}).status_code==403
            assert first.post('/action/30/0',json={'op':'theme','theme':'dark'},headers={'Origin':'https://evil.example'}).status_code==403
            assert first.post('/action/30/0',json={'op':'deletePlaylist','id':{}}).status_code==400
            started=event(1,0);gen=started['state']['generation']
            assert started['media']['command']=='play' and started['state']['status']==0
            acknowledged=event(13,gen);assert acknowledged['state']['status']==1
            assert event(13,gen+999)['state']['status']==1
            assert second.get('/state').json()['state']['queue']==[], 'Devices share library, not playback queue'
            queue=event(7,2)['state']['queue'];assert queue==[1,2,2]
            shuffled=event(10);assert sorted(shuffled['state']['queue'])==sorted(queue)
            assert event(14,gen)['state']['queue']==shuffled['state']['queue']
            event(30,body={'op':'theme','theme':'dark'})
            event(30,body={'op':'createPlaylist','name':'Evening 日本語'})
            p=second.get('/state').json()['state']['playlists'][0]
            event(30,body={'op':'addToPlaylist','id':p['id'],'tracks':[1,2]})
            assert second.get('/state').json()['state']['playlists'][0]['tracks']==[1,2]
            ranged=first.get('/audio/1',headers={'Range':'bytes=0-3'})
            assert ranged.status_code==206 and ranged.content==b'test'
            assert first.get('/art/1').status_code==200
            saved_cookie=second.cookies.get('salt_session')
            first.post('/logout').raise_for_status()
            assert first.get('/audio/1').status_code==401
            assert second.get('/audio/1').status_code==200
        app.state.cleanup()
        restarted=create_app(home,BUILD/'cloud-controller','a-private-test-password',False)
        with TestClient(restarted) as restored:
            restored.cookies.set('salt_session',saved_cookie)
            state=restored.get('/state').json()['state']
            assert state['theme']=='dark' and state['playlists'][0]['tracks']==[1,2]
        restarted.state.cleanup()
        changed=create_app(home,BUILD/'cloud-controller','a-new-private-password',False)
        with TestClient(changed) as revoked:
            revoked.cookies.set('salt_session',saved_cookie)
            assert revoked.get('/state').status_code==401
        changed.state.cleanup()
    print('PASS: private media, sign-in/out, CSRF/origin checks, CJR browser acknowledgements, isolated playback, cross-device library, restart persistence and credential rotation')

if __name__=='__main__':run()
