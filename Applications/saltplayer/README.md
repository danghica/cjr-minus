# SaltPlayer

A local macOS music player built with cjrminus and the repository's webview UI
library. The Lean source emits the Cangjie controller. A small Swift service uses
Apple frameworks for playback, metadata and the native file chooser.

There is also a private hosted edition at
[saltplayer-production.up.railway.app](https://saltplayer-production.up.railway.app).
It keeps uploaded music and playlists on Railway and plays audio in the browser.
The same emitted CJR controller manages its queues. See [hosted deployment](hosted/README.md)
for the deployment, sign-in and storage details.

## Build and run

From the repository root:

```sh
python3 Applications/saltplayer/build.py --check --run
```

Open the printed `http://127.0.0.1:…/` address. Choose **Import music** to select
files or folders. SaltPlayer copies music into `~/Music/SaltPlayer/Music` and
keeps its records in `~/Music/SaltPlayer/library.json`. Originals are left intact.
Byte-identical files are imported once; different files with the same name get
separate destinations. Unsupported, corrupt and very small files are reported
in the import log. Hidden folders and directory symlinks are skipped.

Requirements: the repository's pinned Lean toolchain, Cangjie 1.0.5, Apple's
command-line developer tools (`swiftc`, `xcrun`), and a current desktop browser.
The build discovers the compiler in `CJC`, on PATH, or at the same local location
used by `tests/native_printer.py`. No FFmpeg, Python media package or web package
installation is needed. Validation has been performed on Apple Silicon macOS.

After building, launch without rebuilding:

```sh
python3 Applications/saltplayer/run.py
```

Set `SALTPLAYER_HOME` to an absolute directory to use a separate library, for
example for testing. Do not run two instances against the same library. A
corrupt or unsupported library file causes startup to fail rather than silently
overwriting saved records. Back up the entire SaltPlayer folder to back up both
music and records.

## Core release

- MP3, AAC/ADTS, AAC or ALAC in M4A, FLAC, PCM WAV and AIFF/AIF.
- Songs, albums and artists; scoped search; album/artist/playlist details.
- Play/pause/resume, previous/next, seek, volume, shuffle, repeat queue/track,
  Play Next, queue selection/removal/clear, mini and expanded player.
- Playlist creation, rename, deletion and adding/removing selected tracks.
- Persistent library, playlists and light/dark/system appearance.
- Embedded artwork, folder cover fallback and placeholder artwork. Covers are
  cached as small PNG previews and fetched lazily by the browser.

Select a song to use the displayed list as the playback queue. **Play Next**
inserts after the selected occurrence without interrupting it. Queue duplicates
are allowed. Shuffle uses random insertion and preserves occurrences; uniform
random distribution is not a proof claim. Clearing the queue stops playback.
On restart, the saved library and preferences return; playback starts stopped.

Protected media and unsupported codec/container combinations produce errors.
ALAC refers to an M4A container, not an arbitrary raw `.alac` file. Missing tags
fall back to filename, source folder and “Unknown Artist”. Missing managed files
produce a playback error and keep the rest of the library usable.

Lyrics, listening statistics, annual reports, source-file deletion, system media
notifications and other operating systems are deferred, as agreed in the plan.
The original specification and historical GUI cases are reference material;
their earlier pass/fail results are not validation of this implementation.

## Architecture

`Player.lean` owns queue construction, insertion/removal, shuffle, current
position, repeat mode, navigation page and playback transitions. These exact
CJR expressions are emitted to `.lake/saltplayer/player.cj`.

`SaltHost.cj` connects the generated controller to the reusable
`Applications/webview/BrowserApp.cj` transport. It serves static browser assets,
serializes requests through the CJR worker and communicates with the service
over private standard-input/output pipes. The browser renders library records;
it does not maintain a second playback queue or play audio itself.

`SaltService.swift` uses `AVAudioPlayer`, `AVURLAsset`, AudioToolbox, AppKit and
CryptoKit. It owns metadata, copied files and saved records, and reports
acknowledgements and completion generation IDs. Stale completion from a replaced
audio player cannot advance the current queue. The service runs its macOS UI and
audio callbacks on the main event loop. The chooser is asynchronous, allowing
existing audio to continue while it is open.

The application listens only on loopback. The transport checks Host and POST
Origin, bounds requests and event numbers, escapes library text in browser
markup, and serves only named static assets and numeric artwork IDs. It loads
no third-party browser resources. Closing the tab leaves the application
running; **Close SaltPlayer** stops playback and closes the local service.

## Proofs and tests

```sh
python3 Applications/saltplayer/build.py --check
python3 Applications/saltplayer/test_controller.py
python3 Applications/saltplayer/test_player.py
Applications/webview/check-race-freedom.sh
```

The audio integration test requires access to macOS audio services and loopback
networking. It creates an isolated temporary library, synthesizes short audio
fixtures with `afconvert`, and uses a read-only MP3 sample shipped with macOS.
It does not read or alter the user's music library. A different macOS version
may require adjusting that system MP3 fixture path.

`Proof/PlayerProof.lean` proves:

1. Selected positions are valid after normalization, including the empty queue.
2. Persistent Play Next insertion preserves prefix/suffix order and the current
   occurrence. `insert_correct` relates the actual exported CJR function to the
   list model through the real CJR object heap.
3. Every exported shuffle step consumes one source occurrence, and a complete
   trace of those CJR steps preserves the queue permutation.
4. Play, acknowledged playback, pause and stop obey the defined status
   transitions; valid statuses and completed-boundary normalization compose
   across event sequences. The exported scalar functions have CJR evaluation
   proofs, not just independent mathematical specifications.

The proof file checks that the emitted function bodies are the proof subjects
and prints their axiom dependencies. There are no unfinished proof placeholders.
The native controller tests compare 266 position cases, 24 status transitions
and 120 insertion/removal traces with an independent model. The end-to-end test
checks real format playback, tagged FLAC and embedded artwork, copying,
deduplication, persistence, Unicode, queue behavior, origin checks and shutdown.

**Proof boundary:** these are proofs about CJR transition expressions and traces
of the exported operations. They are not a full formal verification of the
browser, event-loop plumbing, Cangjie compiler/runtime, Apple decoders, disk
atomicity or audible output. Those boundaries have integration checks and
explicit host assumptions. The existing webview controls race-freedom theorem
continues to cover its original fixture; it does not automatically cover the
new player transport or application.

Build products, generated Cangjie, temporary SDK compatibility files and test
fixtures stay under `.lake/saltplayer`, outside versioned source.
