#!/usr/bin/env python3
"""Real macOS helper + emitted Cangjie + HTTP integration checks.
Uses an isolated temporary library. Never reads the user's music library.
Run build.py --check first. macOS audio-service access is required.
"""
import base64
import json
import math
import os
from pathlib import Path
import select
import shutil
import struct
import subprocess
import tempfile
import time
import urllib.request
import urllib.error
import wave
import zlib

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / '.lake/saltplayer'

def fixtures(path):
    path.mkdir()
    with wave.open(str(path / 'tone.wav'), 'wb') as f:
        f.setparams((1, 2, 44100, 0, 'NONE', 'not compressed'))
        f.writeframes(b''.join(struct.pack('<h', int(800 * math.sin(2 * math.pi * 440 * i / 44100))) for i in range(44100 * 2)))
    for name, args in [('tone.aiff', ['AIFF', 'BEI16']), ('tone.flac', ['flac', 'flac']), ('tone-aac.m4a', ['m4af', 'aac ']), ('tone-alac.m4a', ['m4af', 'alac']), ('tone.aac', ['adts', 'aac '])]:
        subprocess.run(['/usr/bin/afconvert', '-f', args[0], '-d', args[1], str(path / 'tone.wav'), str(path / name)], check=True, capture_output=True)
    source = Path('/System/Library/PrivateFrameworks/PersonalAudio.framework/Versions/A/Resources/Enrollment_1.mp3')
    if not source.exists():
        raise RuntimeError('Set up a local MP3 fixture on this macOS version before running the format matrix')
    shutil.copyfile(source, path / 'tone.mp3')
    # Add standard FLAC Vorbis-comment metadata without re-encoding audio.
    flac = path / 'tone.flac'
    data = flac.read_bytes()
    cursor = 4
    blocks = []
    while True:
        header = data[cursor:cursor + 4]
        size = int.from_bytes(header[1:], 'big')
        blocks.append((header[0] & 127, data[cursor + 4:cursor + 4 + size]))
        cursor += 4 + size
        if header[0] & 128:
            break
    def string(value):
        raw = value.encode(); return struct.pack('<I', len(raw)) + raw
    comments = string('SaltPlayer test') + struct.pack('<I', 4) + b''.join(string(x) for x in ['TITLE=Sea Glass', 'ARTIST=Test Artist', 'ALBUM=Quiet Rooms', 'TRACKNUMBER=3'])
    def chunk(kind, data):
        return len(data).to_bytes(4,'big') + kind + data + zlib.crc32(kind+data).to_bytes(4,'big')
    png = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR',struct.pack('>IIBBBBB',16,16,8,2,0,0,0)) + chunk(b'IDAT',zlib.compress(b''.join(b'\0'+bytes([70,100,85])*16 for _ in range(16)))) + chunk(b'IEND',b'')
    picture = struct.pack('>II',3,9) + b'image/png' + struct.pack('>IIIIII',0,16,16,24,0,len(png)) + png
    blocks = [(kind, block) for kind, block in blocks if kind not in (4,6)] + [(4, comments), (6,picture)]
    flac.write_bytes(b'fLaC' + b''.join(bytes([kind | (128 if i == len(blocks)-1 else 0)]) + len(block).to_bytes(3,'big') + block for i,(kind,block) in enumerate(blocks)) + data[cursor:])
    (path / 'unsupported.txt').write_text('Not audio')
    (path / 'tiny.mp3').write_bytes(b'bad')
    shutil.copyfile(path / 'tone.wav', path / 'duplicate.wav')
    hidden = path / '.hidden'; hidden.mkdir(); shutil.copyfile(path / 'tone.wav', hidden / 'hidden.wav')

def receive(process, command):
    process.stdin.write(command + '\n'); process.stdin.flush()
    if not select.select([process.stdout], [], [], 30)[0]:
        raise AssertionError('Audio service timed out')
    line = process.stdout.readline()
    if not line:
        raise AssertionError('Audio service exited: ' + process.stderr.read())
    prefix, ended, data = line.rstrip('\n').split('\t',2)
    return prefix, int(ended), json.loads(data)

def run():
    with tempfile.TemporaryDirectory(prefix='saltplayer-check-') as temp:
        temp = Path(temp)
        env = dict(os.environ, SALTPLAYER_HOME=str(temp/'library'))
        env.update(json.loads((OUT/'environment.json').read_text()))
        fixtures(temp/'sources')
        helper = subprocess.Popen([str(OUT/'salt-service')], env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, bufsize=1)
        try:
            receive(helper, 'import\t' + json.dumps([str(temp/'sources')]))
            for _ in range(100):
                _,_,state = receive(helper, 'view\t0\t{}')
                if not state['importing']: break
                time.sleep(.05)
            assert len(state['allTracks']) == 7, state['importLog']
            flac = next(t for t in state['allTracks'] if t['format']=='FLAC')
            assert (flac['title'],flac['artist'],flac['album']) == ('Sea Glass','Test Artist','Quiet Rooms'), flac
            assert flac.get('artworkURL'), 'Embedded FLAC artwork was not imported'
            assert len(list((temp/'library/Music').iterdir())) == 7
            assert (temp/'sources/tone.wav').exists()
            for track in state['allTracks']:
                ok,_,_ = receive(helper, f"play\t{track['id']}\t{track['id']}")
                assert ok != '!', track
                receive(helper, 'pause'); receive(helper,'resume'); receive(helper,'seek\t1'); receive(helper,'volume\t15')
            short = next(t for t in state['allTracks'] if t['format']=='WAV')
            receive(helper, f"play\t{short['id']}\t900")
            receive(helper, 'seek\t1.85')
            time.sleep(.4)
            _,ended,_ = receive(helper, 'view\t0\t{}')
            assert ended == 900, 'Completion did not carry the current generation'
            receive(helper, 'stop')
            receive(helper, 'view\t0\t' + json.dumps({'op':'createPlaylist','name':'Evening 日本語'}))
            receive(helper, 'view\t0\t' + json.dumps({'op':'theme','theme':'dark'}))
            first_id = state['allTracks'][0]['id']
        finally:
            helper.stdin.write('quit\n'); helper.stdin.flush(); helper.wait(timeout=5)
        shutil.rmtree(temp/'sources')
        # Restart using copied music; the source directory no longer exists.
        native = subprocess.Popen([str(OUT/'saltplayer')], env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, bufsize=1)
        try:
            assert select.select([native.stdout],[],[],20)[0], 'Native startup timed out'
            address = native.stdout.readline().strip().split('SaltPlayer: ')[-1].rstrip('/')
            def request(code=None, value=0, body=None, origin=True):
                path = '/state' if code is None else f'/action/{code}/{value}'
                headers = {'Content-Type':'application/json'}
                if origin: headers['Origin']=address
                req=urllib.request.Request(address+path, data=None if code is None else json.dumps(body or {}).encode(), headers=headers)
                with urllib.request.urlopen(req,timeout=30) as response:
                    return json.load(response)['state']
            state = request()
            assert state.get('theme')=='dark' and state['playlists'][0]['name']=='Evening 日本語', state
            assert len(state['allTracks'])==7
            with urllib.request.urlopen(address) as response:
                assert b'SaltPlayer' in response.read()
                assert "script-src 'self'" in response.headers['Content-Security-Policy']
            with urllib.request.urlopen(address+flac['artworkURL']) as response:
                assert response.headers['Content-Type']=='image/png' and response.read().startswith(b'\x89PNG')
            try: request(30,body={'op':'theme','theme':'light'},origin=False); assert False,'Cross-origin mutation accepted'
            except urllib.error.HTTPError as error: assert error.code==403
            state=request(1,2); original=state['queue']; current=state['position']
            assert len(original)==7 and current==2 and state['status']==1
            next_id=state['allTracks'][0]['id']
            state=request(7,next_id)
            assert state['queue']==original[:3]+[next_id]+original[3:]
            assert state['position']==2
            state=request(2); assert state['status']==2
            state=request(5,1); state=request(2); assert state['status']==1 and state['elapsed']>=.8
            for _ in range(3):
                before=state['queue']
                state=request(10)
                assert sorted(state['queue'])==sorted(before) and 0<=state['position']<len(state['queue'])
            state=request(8,state['position']); assert 0<=state['position']<len(state['queue'])
            stable=state['queue']; state=request(7,999999); assert state['queue']==stable
            state=request(12,999999); assert state['queue']==stable
            state=request(9); assert state['queue']==[] and state['position']==-1 and state['status']==0
            state=request(7,next_id); assert state['queue']==[next_id] and state['position']==0
            state=request(2); assert state['status']==1
            state=request(30,body={'op':'search','query':'Sea Glass'}); assert len(state['tracks'])==1
            state=request(30,body={'op':'addToPlaylist','id':state['playlists'][0]['id'],'tracks':[next_id]})
            assert state['playlists'][0]['tracks']==[next_id]
            request(99); native.wait(timeout=10); assert native.returncode==0
            print('PASS: 7 format/container variants; tagged FLAC; managed copies; dedup; persistence; Unicode; CJR queue/playback; origin checks; clean shutdown')
        finally:
            if native.poll() is None: native.terminate(); native.wait(timeout=5)
            errors=native.stderr.read()
            if errors: print(errors)

if __name__=='__main__': run()
