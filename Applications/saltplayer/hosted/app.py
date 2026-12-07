"""Private hosted library. Queue/order/status decisions run in emitted CJR.

One owner account, durable SQLite/catalog/files, separate playback per browser
tab. No imported file, artwork or playback rendition is served anonymously.
"""
from contextlib import contextmanager
import asyncio
import atexit
import hashlib
import hmac
import json
import logging
import math
import os
from pathlib import Path
import secrets
import select
import shutil
import sqlite3
import subprocess
import threading
import time
from urllib.parse import unquote, urlsplit

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import FileResponse, HTMLResponse, JSONResponse, RedirectResponse

ROOT = Path(__file__).resolve().parents[1]
LOG = logging.getLogger('saltplayer')
EXTENSIONS = {'.mp3', '.aac', '.m4a', '.flac', '.wav', '.aiff', '.aif'}


def digest(value):
    return hashlib.sha256(value.encode()).hexdigest()


class Controller:
    def __init__(self, executable):
        self.process = subprocess.Popen([str(executable)], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=subprocess.DEVNULL, text=True, bufsize=1)
        self.lock = threading.RLock()
        self.page = 0
        self.scope = ''
        self.search = ''
        self.message = 'Your private music library. Upload files to begin.'
        self.log = []
        self.touched = time.monotonic()

    def event(self, code, value, context, catalog):
        with self.lock:
            self.touched = time.monotonic()
            if self.process.poll() is not None:
                raise HTTPException(503, 'The player restarted. Refresh this page to reconnect.')
            line = f'{code}\t{value}\t' + ','.join(map(str, context)) + '\t' + ','.join(map(str, catalog))
            try:
                self.process.stdin.write(line + '\n'); self.process.stdin.flush()
                if not select.select([self.process.stdout], [], [], 20)[0]:
                    self.close(); raise HTTPException(503, 'The player timed out. Refresh to reconnect.')
                result = self.process.stdout.readline().rstrip('\n').split('\t')
                if len(result) != 7:
                    self.close(); raise HTTPException(503, 'The player could not process that action.')
                queue, index, status, generation, repeat, command, argument = result
                return {'queue': list(map(int, queue.split(','))) if queue else [], 'position': int(index),
                        'status': int(status), 'generation': int(generation), 'repeatMode': int(repeat),
                        'media': {'command': command, 'value': int(argument), 'generation': int(generation)}}
            except (OSError, ValueError):
                self.close(); raise HTTPException(503, 'The player restarted. Refresh to reconnect.')

    def close(self):
        if self.process.poll() is None:
            self.process.terminate()
            try: self.process.wait(timeout=3)
            except subprocess.TimeoutExpired: self.process.kill(); self.process.wait()


def create_app(storage=None, controller=None, password=None, secure=None):
    home = Path(storage or os.environ.get('SALTPLAYER_HOME', '/data'))
    executable = Path(controller or os.environ.get('SALTPLAYER_CONTROLLER', '/app/build/cloud-controller'))
    password = password or os.environ.get('SALTPLAYER_PASSWORD', '')
    username = os.environ.get('SALTPLAYER_USERNAME', 'owner')
    secure = secure if secure is not None else os.environ.get('COOKIE_SECURE', '1') == '1'
    max_file = int(os.environ.get('MAX_UPLOAD_MB', '250')) * 1024 * 1024
    quota = int(os.environ.get('LIBRARY_QUOTA_MB', '800')) * 1024 * 1024
    if len(password) < 12:
        raise RuntimeError('Set SALTPLAYER_PASSWORD to a private password of at least 12 characters')
    for folder in ('Music', 'Playback', 'Artwork', 'Incoming'):
        (home / folder).mkdir(parents=True, exist_ok=True)
    database = home / 'library.sqlite'
    upload_lock = threading.Lock()
    registry_lock = threading.RLock()
    controllers = {}

    @contextmanager
    def db(write=False):
        con = sqlite3.connect(database, timeout=30)
        con.row_factory = sqlite3.Row
        try:
            if write: con.execute('BEGIN IMMEDIATE')
            yield con
            con.commit()
        except BaseException:
            con.rollback(); raise
        finally: con.close()

    with db() as con:
        con.execute('PRAGMA journal_mode=WAL')
        con.executescript('''
        CREATE TABLE IF NOT EXISTS meta(key TEXT PRIMARY KEY, value TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS tracks(id INTEGER PRIMARY KEY, digest TEXT UNIQUE NOT NULL,
          file TEXT NOT NULL, playback TEXT NOT NULL, artwork TEXT, record TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS playlists(id INTEGER PRIMARY KEY, name TEXT NOT NULL, tracks TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS sessions(token TEXT PRIMARY KEY, csrf TEXT NOT NULL, expires REAL NOT NULL);
        CREATE TABLE IF NOT EXISTS attempts(bucket TEXT PRIMARY KEY, started REAL NOT NULL, count INTEGER NOT NULL);
        INSERT OR IGNORE INTO meta VALUES('theme','system');
        ''')
        row = con.execute("SELECT value FROM meta WHERE key='passwordSalt'").fetchone()
        salt = bytes.fromhex(row['value']) if row else secrets.token_bytes(32)
        password_hash = hashlib.pbkdf2_hmac('sha256', password.encode(), salt, 600000).hex()
        old = con.execute("SELECT value FROM meta WHERE key='passwordHash'").fetchone()
        if old and not hmac.compare_digest(old['value'], password_hash): con.execute('DELETE FROM sessions')
        con.execute("INSERT OR REPLACE INTO meta VALUES('passwordSalt',?)", (salt.hex(),))
        con.execute("INSERT OR REPLACE INTO meta VALUES('passwordHash',?)", (password_hash,))

    app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)

    @app.exception_handler(HTTPException)
    async def errors(request, error):
        return JSONResponse({'error': error.detail}, status_code=error.status_code, headers=error.headers)

    @app.middleware('http')
    async def protections(request, call_next):
        if request.method not in ('GET', 'HEAD', 'OPTIONS'):
            origin = request.headers.get('origin', '')
            parsed = urlsplit(origin)
            allowed = os.environ.get('PUBLIC_ORIGIN')
            valid = origin == allowed if allowed else parsed.scheme in ('http', 'https') and parsed.netloc == request.headers.get('host')
            if not valid or request.headers.get('sec-fetch-site') == 'cross-site':
                response = JSONResponse({'error': 'Cross-site request rejected.'}, status_code=403)
            else: response = await call_next(request)
        else: response = await call_next(request)
        response.headers['Cache-Control'] = 'no-store'
        response.headers['X-Content-Type-Options'] = 'nosniff'
        response.headers['Referrer-Policy'] = 'same-origin'
        response.headers['Content-Security-Policy'] = "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' data:; media-src 'self'; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'self'"
        if secure: response.headers['Strict-Transport-Security'] = 'max-age=31536000'
        return response

    def session(request, mutate=False):
        token = request.cookies.get('salt_session', '')
        if len(token) > 200: raise HTTPException(401, 'Please sign in.')
        with db() as con:
            row = con.execute('SELECT * FROM sessions WHERE token=? AND expires>?', (digest(token), time.time())).fetchone()
        if row is None: raise HTTPException(401, 'Please sign in.')
        if mutate and not hmac.compare_digest(request.headers.get('x-csrf-token', ''), row['csrf']):
            raise HTTPException(403, 'Refresh the page before trying again.')
        return dict(row)

    def player(request, owner):
        tab = request.headers.get('x-player-id', 'default')
        if len(tab) > 80 or not all(c.isalnum() or c in '-_' for c in tab):
            raise HTTPException(400, 'Invalid player identifier')
        key = (owner['token'], tab)
        with registry_lock:
            for old_key, item in list(controllers.items()):
                if time.monotonic() - item.touched > 1800 or item.process.poll() is not None:
                    item.close(); del controllers[old_key]
            if key not in controllers:
                if len(controllers) >= 12: raise HTTPException(429, 'Too many active players. Close an unused tab and try later.')
                controllers[key] = Controller(executable)
            return controllers[key]

    def records():
        with db() as con:
            tracks = [json.loads(row['record']) for row in con.execute('SELECT record FROM tracks ORDER BY id')]
            lists = [{'id': r['id'], 'name': r['name'], 'tracks': json.loads(r['tracks'])} for r in con.execute('SELECT * FROM playlists ORDER BY id')]
            theme = con.execute("SELECT value FROM meta WHERE key='theme'").fetchone()['value']
        return tracks, lists, theme

    def view(item, tracks, lists):
        selected = tracks
        if item.page == 1 and item.scope: selected = [t for t in selected if t['album'] == item.scope]
        if item.page == 2 and item.scope: selected = [t for t in selected if item.scope in (t['artist'], t['albumArtist'])]
        if item.page == 3 and item.scope:
            playlist = next((p for p in lists if str(p['id']) == item.scope), {'tracks': []})
            lookup = {t['id']: t for t in tracks}; selected = [lookup[i] for i in playlist['tracks'] if i in lookup]
        else: selected = sorted(selected, key=lambda t: (t['album'].casefold(), t['disc'], t['number'], t['title'].casefold()))
        if item.search:
            term = item.search.casefold()
            selected = [t for t in selected if term in f"{t['title']} {t['artist']} {t['album']}".casefold()]
        return selected

    async def body_json(request):
        if request.headers.get('content-type', '').split(';')[0] != 'application/json': raise HTTPException(415, 'JSON required')
        data = bytearray()
        async for chunk in request.stream():
            data.extend(chunk)
            if len(data) > 16384: raise HTTPException(413, 'Request too large')
        try: result = json.loads(data)
        except (ValueError, UnicodeDecodeError): raise HTTPException(400, 'Invalid JSON')
        if not isinstance(result, dict): raise HTTPException(400, 'Object required')
        return result

    def library_action(item, body):
        op = body.get('op', '')
        if op in ('renamePlaylist','deletePlaylist','addToPlaylist','removeFromPlaylist') and type(body.get('id')) is not int:
            raise HTTPException(400, 'Invalid playlist identifier')
        with db(write=True) as con:
            if op == 'browse': item.scope = str(body.get('scope', ''))[:500]; item.search = ''
            elif op == 'search': item.search = str(body.get('query', ''))[:500]
            elif op == 'theme':
                if body.get('theme') not in ('system', 'light', 'dark'): raise HTTPException(400, 'Invalid theme')
                con.execute("UPDATE meta SET value=? WHERE key='theme'", (body['theme'],))
            elif op in ('createPlaylist', 'renamePlaylist'):
                name = str(body.get('name', '')).strip()
                if not 1 <= len(name) <= 100: raise HTTPException(400, 'Use a playlist name of 1–100 characters')
                if op == 'createPlaylist': con.execute('INSERT INTO playlists(name,tracks) VALUES(?,?)', (name, '[]'))
                else: con.execute('UPDATE playlists SET name=? WHERE id=?', (name, body.get('id')))
            elif op == 'deletePlaylist':
                con.execute('DELETE FROM playlists WHERE id=?', (body.get('id'),))
                if item.scope == str(body.get('id')): item.scope = ''
            elif op in ('addToPlaylist', 'removeFromPlaylist'):
                row = con.execute('SELECT tracks FROM playlists WHERE id=?', (body.get('id'),)).fetchone()
                if row is None: raise HTTPException(404, 'Playlist not found')
                ids = body.get('tracks', [])
                if not isinstance(ids, list) or len(ids) > 10000 or not all(type(i) is int for i in ids):
                    raise HTTPException(400, 'Invalid track selection')
                known = {r['id'] for r in con.execute('SELECT id FROM tracks')}; ids = [i for i in ids if i in known]
                old = json.loads(row['tracks'])
                updated = list(dict.fromkeys(old + ids)) if op == 'addToPlaylist' else [i for i in old if i not in set(ids)]
                con.execute('UPDATE playlists SET tracks=? WHERE id=?', (json.dumps(updated), body.get('id')))
            elif op not in ('', 'import'):
                raise HTTPException(400, 'Unknown library action')

    def snapshot(item, owner, code=0, value=0):
        with item.lock:
            tracks, lists, theme = records()
            selected = view(item, tracks, lists)
            result = item.event(code, value, [t['id'] for t in selected], [t['id'] for t in tracks])
            mode = result.pop('repeatMode'); media = result.pop('media')
            return {'repeatMode': mode, 'media': media, 'state': {
                **result, 'hosted': True, 'csrf': owner['csrf'], 'tracks': selected, 'allTracks': tracks,
                'playlists': lists, 'theme': theme, 'page': item.page, 'scope': item.scope, 'search': item.search,
                'message': item.message, 'importLog': item.log[-200:], 'importing': False,
                'importCount': len(item.log), 'importTotal': len(item.log),
                'elapsed': 0, 'duration': 0, 'volume': .75}}

    @app.get('/health')
    def health(): return {'ok': True}

    @app.get('/')
    def index(request: Request):
        try: session(request)
        except HTTPException: return RedirectResponse('/login', status_code=303)
        text = (ROOT/'ui/index.html').read_text().replace('<script src="/app.js"', '<script src="/hosted.js" defer></script><script src="/app.js"')
        text = text.replace('Local files. All yours.', 'Private library. All yours.').replace('SAVED ON YOUR MAC', 'YOUR PRIVATE MUSIC LIBRARY').replace('Close SaltPlayer</button>', 'Sign out</button>')
        return HTMLResponse(text)

    @app.get('/login')
    def login_page(): return FileResponse(ROOT/'hosted/login.html', media_type='text/html')

    @app.get('/{asset}')
    def asset(asset: str):
        names = {'style.css': ROOT/'ui/style.css', 'app.js': ROOT/'ui/app.js', 'hosted.js': ROOT/'hosted/hosted.js', 'login.js': ROOT/'hosted/login.js'}
        if asset not in names: raise HTTPException(404, 'Not found')
        return FileResponse(names[asset], media_type='text/css' if asset.endswith('.css') else 'text/javascript')

    @app.post('/login')
    async def login(request: Request):
        body = await body_json(request)
        supplied = body.get('password', '')
        if not isinstance(supplied, str) or len(supplied) > 1000: raise HTTPException(400, 'Invalid sign-in')
        bucket = 'login'
        with db(write=True) as con:
            row = con.execute('SELECT * FROM attempts WHERE bucket=?', (bucket,)).fetchone()
            if row and row['started'] > time.time()-900 and row['count'] >= 30: raise HTTPException(429, 'Too many sign-in attempts. Try again in 15 minutes.')
            if not row or row['started'] <= time.time()-900:
                con.execute('INSERT OR REPLACE INTO attempts VALUES(?,?,0)', (bucket, time.time()))
            con.execute('UPDATE attempts SET count=count+1 WHERE bucket=?', (bucket,))
        test = await asyncio.to_thread(hashlib.pbkdf2_hmac, 'sha256', supplied.encode(), salt, 600000)
        if not hmac.compare_digest(test.hex(), password_hash) or body.get('username') != username:
            raise HTTPException(401, 'Incorrect username or password')
        token = secrets.token_urlsafe(32); csrf = secrets.token_urlsafe(32)
        with db(write=True) as con:
            con.execute('DELETE FROM sessions WHERE expires<?', (time.time(),))
            con.execute('DELETE FROM attempts WHERE bucket=?', (bucket,))
            con.execute('INSERT INTO sessions VALUES(?,?,?)', (digest(token), csrf, time.time()+30*86400))
        response = JSONResponse({'ok': True})
        response.set_cookie('salt_session', token, max_age=30*86400, secure=secure, httponly=True, samesite='strict')
        return response

    @app.post('/logout')
    def logout(request: Request):
        owner = session(request, True)
        with db(write=True) as con: con.execute('DELETE FROM sessions WHERE token=?', (owner['token'],))
        with registry_lock:
            for key in list(controllers):
                if key[0] == owner['token']: controllers.pop(key).close()
        response = JSONResponse({'ok': True}); response.delete_cookie('salt_session')
        return response

    # Define /state before the generic static route would be selected.
    def get_state(request: Request):
        owner = session(request)
        return snapshot(player(request, owner), owner)
    app.add_api_route('/state', get_state, methods=['GET'])
    # FastAPI/Starlette matches routes in registration order.
    static_route = next(r for r in app.router.routes if getattr(r, 'path', '') == '/{asset}')
    app.router.routes.remove(static_route); app.router.routes.append(static_route)

    @app.post('/action/{code}/{value}')
    async def action(code: int, value: int, request: Request):
        owner = session(request, True)
        if code not in (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,20,30) or not -1 <= value <= 10**12:
            raise HTTPException(400, 'Invalid player action')
        body = await body_json(request)
        item = player(request, owner)
        def perform():
            with item.lock:
                if code == 20:
                    if not 0 <= value <= 4: raise HTTPException(400, 'Invalid page')
                    item.page = value
                library_action(item, body)
                return snapshot(item, owner, code, value)
        return await asyncio.to_thread(perform)

    def media_record(track_id, column):
        with db() as con: row = con.execute(f'SELECT {column} AS path FROM tracks WHERE id=?', (track_id,)).fetchone()
        if row is None or not row['path']: raise HTTPException(404, 'Track unavailable')
        path = home/row['path']
        if not path.is_file(): raise HTTPException(404, 'Track unavailable')
        return path

    @app.api_route('/audio/{track_id}', methods=['GET', 'HEAD'])
    def audio(track_id: int, request: Request):
        session(request)
        return FileResponse(media_record(track_id, 'playback'), media_type='audio/mpeg')

    @app.get('/art/{track_id}')
    def artwork(track_id: int, request: Request):
        session(request)
        return FileResponse(media_record(track_id, 'artwork'), media_type='image/png')

    def inspect_upload(path, name, folder, file_digest):
        def tool(args, timeout=90):
            try: return subprocess.run(args, capture_output=True, timeout=timeout, check=True)
            except (subprocess.SubprocessError, OSError): raise HTTPException(422, 'This file could not be decoded as supported audio')
        raw = tool(['ffprobe','-v','error','-protocol_whitelist','file,pipe','-show_format','-show_streams','-of','json',str(path)],30)
        try:
            info = json.loads(raw.stdout)
            stream = next(s for s in info['streams'] if s['codec_type']=='audio')
            duration = float(info['format'].get('duration', stream.get('duration', 0)))
            codec = stream.get('codec_name', '')
            if not math.isfinite(duration) or not 0 < duration <= 86400 or not (codec in ('mp3','aac','alac','flac') or codec.startswith('pcm_')): raise ValueError()
        except (KeyError, ValueError, StopIteration): raise HTTPException(422, 'Unsupported or protected audio encoding')
        with db() as con:
            if con.execute('SELECT 1 FROM tracks WHERE digest=?', (file_digest,)).fetchone():
                return None
            if con.execute('SELECT count(*) FROM tracks').fetchone()[0] >= 10000: raise HTTPException(413, 'Library limit reached')
        identity = secrets.token_hex(16)
        original = home/'Music'/f'{identity}{Path(name).suffix.lower()}'
        playback = home/'Playback'/f'{identity}.mp3'
        art = home/'Artwork'/f'{identity}.png'
        try:
            tool(['ffmpeg','-nostdin','-v','error','-protocol_whitelist','file,pipe','-i',str(path),'-map','0:a:0','-vn','-c:a','libmp3lame','-b:a','192k','-y',str(playback)],120)
            has_picture = any(s.get('codec_type')=='video' and s.get('disposition',{}).get('attached_pic') for s in info['streams'])
            if has_picture:
                try: tool(['ffmpeg','-nostdin','-v','error','-protocol_whitelist','file,pipe','-i',str(path),'-map','0:v:0','-frames:v','1','-vf','scale=256:256:force_original_aspect_ratio=decrease','-y',str(art)],30)
                except HTTPException: art.unlink(missing_ok=True)
            used = sum(p.stat().st_size for category in ('Music','Playback','Artwork') for p in (home/category).iterdir() if p.is_file())
            if used + path.stat().st_size > quota: raise HTTPException(413, 'Library storage is full')
            os.replace(path, original)
            tags = {k.lower():str(v).strip() for source in (info['format'].get('tags',{}), stream.get('tags',{})) for k,v in source.items()}
            def number(key):
                try: return max(0,int(tags.get(key,'0').split('/')[0]))
                except ValueError: return 0
            record = {'title': tags.get('title') or Path(name).stem, 'artist': tags.get('artist') or 'Unknown Artist',
                      'album': tags.get('album') or folder or 'Uploads', 'albumArtist': tags.get('album_artist',''),
                      'composer': tags.get('composer',''), 'number': number('track'), 'disc': number('disc'),
                      'year': tags.get('date',''), 'duration': duration, 'size': original.stat().st_size,
                      'format': Path(name).suffix[1:].upper()}
            with db(write=True) as con:
                cursor = con.execute('INSERT INTO tracks(digest,file,playback,artwork,record) VALUES(?,?,?,?,?)',
                    (file_digest,str(original.relative_to(home)),str(playback.relative_to(home)),str(art.relative_to(home)) if art.exists() else None,'{}'))
                record['id'] = cursor.lastrowid
                if art.exists(): record['artworkURL'] = f"/art/{record['id']}"
                con.execute('UPDATE tracks SET record=? WHERE id=?',(json.dumps(record),record['id']))
            return record
        except BaseException:
            for file in (original,playback,art): file.unlink(missing_ok=True)
            raise

    @app.post('/upload')
    async def upload(request: Request):
        owner = session(request, True)
        if request.headers.get('content-type','') != 'application/octet-stream': raise HTTPException(415, 'Upload audio bytes')
        name = Path(unquote(request.headers.get('x-filename','')).replace('\\','/')).name
        folder = Path(unquote(request.headers.get('x-album-folder','')).replace('\\','/')).name[:200]
        if not 1 <= len(name) <= 500 or Path(name).suffix.lower() not in EXTENSIONS: raise HTTPException(415, 'Supported formats: MP3, AAC/M4A, FLAC, WAV and AIFF')
        item = player(request,owner)
        temp = home/'Incoming'/secrets.token_hex(16)
        # A single import worker bounds decoding/storage use. Do not queue an
        # unbounded number of large bodies in server memory.
        if not upload_lock.acquire(blocking=False): raise HTTPException(409, 'Another upload is being processed. Try again shortly.')
        try:
            count=0; hash_value=hashlib.sha256()
            with temp.open('xb') as output:
                async for chunk in request.stream():
                    count += len(chunk)
                    if count > max_file: raise HTTPException(413,'Audio file exceeds the upload size limit')
                    output.write(chunk); hash_value.update(chunk)
            if count < 1024: raise HTTPException(422,'Audio file is smaller than 1 KB')
            record = await asyncio.to_thread(inspect_upload,temp,name,folder,hash_value.hexdigest())
            item.message = f"Uploaded {record['title']}" if record else f'{name} is already in your library'
            item.log.append(item.message)
            return {'ok':True,'duplicate':record is None,'track':record}
        finally:
            temp.unlink(missing_ok=True); upload_lock.release()

    def cleanup():
        with registry_lock:
            for item in controllers.values(): item.close()
            controllers.clear()
    atexit.register(cleanup)
    app.state.cleanup = cleanup
    app.state.storage = home
    return app


if __name__ == '__main__':
    import uvicorn
    uvicorn.run(create_app(), host='0.0.0.0', port=int(os.environ.get('PORT','8000')), proxy_headers=True,
                forwarded_allow_ips='*', log_level='info', access_log=False)
