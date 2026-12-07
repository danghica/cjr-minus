# Private SaltPlayer on Railway

Live application: https://saltplayer-production.up.railway.app

Sign in as `owner`. The generated password is stored locally in
`.lake/saltplayer/Railway sign-in.txt`, with owner-only file permissions.
Credentials are not in versioned source or the deployment archive.

Upload audio files, or choose **Import music → Upload a folder** in a browser
that supports folder selection. Sign in on another device to use the same saved
library and playlists. Playback queues are separate for each browser tab/device.
Browser refresh or server restart stops playback; uploaded files and playlists
remain saved.

## What runs in the cloud

- `Player.lean` emits the same Cangjie controller as the local edition.
- `CloudHost.cj` adapts its host calls to a bounded stdin/stdout protocol.
- `app.py` provides sign-in, private file uploads, SQLite records, byte-range
  media responses and one native controller process per active player.
- `hosted.js` plays audio on the listener's device and acknowledges successful
  playback. Completion/error/acknowledgement events carry generation IDs so
  stale events cannot change a replacement track.
- FFprobe validates uploaded audio and extracts metadata. FFmpeg produces
  private MP3 playback copies for consistent browser support. Uploaded originals
  remain saved. MP3, AAC/ADTS, AAC and ALAC in M4A, FLAC, WAV and AIFF are accepted.
  Embedded artwork is extracted where available; missing artwork uses a fallback.

The hosted edition uses the existing player UI and event protocol with an
authenticated web transport. The macOS AppKit/AVFoundation service remains the
local edition's host and is not shipped to Railway.

## Private access and storage

One owner account protects the library across devices. There is no public
registration or anonymous music access. The app checks the session on media,
artwork and library routes. Mutation requests also require a session CSRF token
and the correct Origin. Password derivation, session revocation, sign-out and
login rate limits live on the server. Changing `SALTPLAYER_PASSWORD` and
restarting revokes existing sign-ins.

`/data` is a persistent Railway volume. It contains SQLite records, uploaded
originals, browser playback copies and artwork. The initial application limit is
700 MiB for originals plus playback/artwork, with a 250 MiB limit per upload;
these can be adjusted with `LIBRARY_QUOTA_MB` and `MAX_UPLOAD_MB` while allowing
space for temporary uploads. A single service replica owns the volume.

Railway project: `saltplayer-private`

Project ID: `d038bdd5-7c55-4519-8974-9f7b448d8c15`

Service ID: `10b844dd-ad05-492b-bbf3-7d484274d0ec`

The current infrastructure definition is [railway.ts](railway.ts). Variables
remain unmanaged by infrastructure code so passwords are never imported into
source. The Docker image compiles the CJR output with the pinned Linux Cangjie
1.0.5 SDK; its download is checked against a SHA-256 digest.

## Update the deployment

From the repository root, regenerate and check the CJR output, then stage only
the hosted application:

```sh
python3 Applications/saltplayer/build.py --check
python3 Applications/saltplayer/hosted/stage.py
cd .lake/saltplayer/railway-deploy
railway up --service 10b844dd-ad05-492b-bbf3-7d484274d0ec --detach
```

Staging excludes local music, credentials, native SDKs, test inputs and unrelated
projects. It copies the generated controller, hosted service, shared UI and
Dockerfile. For infrastructure changes, install the `railway` package specified
in the staged `package.json`, then run `railway config plan` and inspect its diff
before `railway config apply`.

## Validation

`test_hosted.py` runs against a native CJR controller compiled locally by
`build_controller.py`. It checks authentication, CSRF/Origin protection, private
range requests, browser acknowledgements, isolated playback, cross-device
playlists, persisted sessions/preferences and credential rotation.

`smoke_deployment.py` reads private credentials locally and exercises the live
Railway service with generated audio. The deployment was checked with seven real
audio/container variants, browser-compatible streaming, deduplication, private
media access, two separate signed-in devices and persistence after a Railway
restart. The existing Lean proofs for queue operations and playback states still
pass. Transcoding, authentication, browser audio and storage remain tested host
boundaries, outside the CJR proof claims.
