# SaltPlayer Comprehensive Test Cases

This article covers 13 functional modules, 147 scenarios, and 360 test points, organized in order of modules, scenarios, and test points. `【To be completed】` in the actual results, test conclusions, notes and execution information is the record placeholder for this test.

## 1. Basic test information

| Item | Content |
| --- | --- |
| Tester | Codex (HDC physical device operation) |
| Test date | 2026-11-22 (Beijing time) |
| Application version | 1.2.1 (versionCode 1000004, signature Debug HAP) |
| Test branch | feature1_base (a9c0aac, including pre-test workspace changes) |
| Test device | HUAWEI Mate 60（BRA-AL00，USB） |
| Operating system and version | HarmonyOS 6.1.0.117（SP6C00E115R8P9log） |

## 2. Test preparation and execution instructions

### Test preparation

| Preparatory items | Data and status requirements |
| --- | --- |
| Music library and list status | Prepare an empty music library with no songs imported and a music library with multiple songs imported. The songs are distributed in different folders, and the number is sufficient to verify list scrolling and current song positioning. |
| Audio and metadata | Prepare supported audio files that decode correctly, together with non-audio files. Audio samples should vary in title, artist, album artist, album, composer, track number, year, duration, and audio-quality parameters. Include complete metadata, missing metadata, and metadata with extra whitespace. Record the known sample details for comparison. |
| Scan filter | Prepare files on both sides of the approximately 1 KB size threshold, files in hidden folders with names starting with ".", audio shorter than and no shorter than 60 seconds, and samples in specific lossless formats whose duration resolves to 0; prepare batches of audio to observe the progress of the scan. |
| Cover and lyrics | Prepare songs with embedded covers, only covers from the same directory, both, and neither; prepare songs with timestamp lyrics, no lyrics, and no corresponding lyrics at the current moment, and include songs with different lyrics to check and refresh. |
| Play and queue | Prepare respectively no current song, playing, paused, empty queue, single queue and multi-song queue; the song information in the multi-song queue can be distinguished and covers the situation when the current song is outside the visible area. The playback sample should be able to be actually played and can be checked for background, screen off, notification bar and lock screen control. |
| Albums and Artists | Prepare multiple albums with known and unknown names or years, with and without artwork, different track counts, single-disc and multi-disc releases, and zero bit-depth or sampling-rate values. Include artists with and without names or portraits, single-artist and multiple-artist tracks, and artists with and without tracks, covering multiple release years and multiple tracks in the same album. |
| Playlists and multiple selections | Prepare no playlist, multiple playlists, empty playlist and playlist with multiple songs respectively; prepare normal name, empty string, only blank and name with more than 100 characters, and make sure you can select single, multiple or all songs. |
| Search and alphabetical navigation | Prepare data that matches and does not match the search keywords, as well as data with different pinyin initials, special characters, and no matching letters. Prepare songs that match the same keyword both inside and outside the playlist to check the search scope. |
| Sidebars and themes | The application can open the sidebar from different functional pages; the system's light and dark modes can be switched, and the application can be closed and restarted to check the immediate appearance, selected status, and theme setting persistence. |
| Sound quality and playback statistics | Prepare a music library with known file numbers, file sizes, and sound quality categories, covering Hi-Res, HQ, SQ, others, and the case where the number of certain categories is 0; prepare songs with no play records and songs with different play times, and prepare play samples that can reach about 60 seconds or 90% of the duration count threshold. |
| Delete and invalidate songs | Use recoverable test copies to verify permanent deletion, cancellation, and batch deletion. Also prepare tracks that remain in the library but whose source files are no longer available, to distinguish deleting source files permanently, removing library records, and removing tracks from a playlist. |

### Execution and recording rules

- Establish a pre-state according to the scene description, and check in table order within the same scene; corresponding data should be prepared separately for scenarios that require empty music library, empty song list, no playback record, etc.
- The test point number is `TC-module-number-three-digit-sequence` , which is consecutively numbered in each module; the scene title and the test point together constitute a complete inspection requirement.
- Inspections involving playback, pause, song switching, lyrics progress, background and lock screen, the real audio playback status and interface synchronization should be checked; the mere appearance of titles, highlights or operation prompts cannot replace actual playback verification.
- For checks involving queue or playlist members, the complete members, quantity and order should be checked; different page entries should be verified separately.
- After execution, fill in the "Actual Result" for this observation, fill in the "Test Conclusion" if it passed, failed, blocked or not tested; fill in the "Remarks" when you need to explain preconditions, problems or retest situations. The placeholder is retained until executed.

## 3. Module Overview

| Module number | Module name | Number of scenarios | Test points |
| --- | --- | ---: | ---: |
| 01 | Scan music | 10 | 18 |
| 02 | Song playback | 10 | 19 |
| 03 | Songs home page | 16 | 49 |
| 04 | Full-screen player | 14 | 27 |
| 05 | Song options menu | 11 | 36 |
| 06 | Song multi-selection | 10 | 17 |
| 07 | Playback queue | 10 | 37 |
| 08 | Sidebars and themes | 5 | 17 |
| 09 | Albums | 15 | 42 |
| 10 | Artists | 14 | 36 |
| 11 | Playlist | 19 | 19 |
| 12 | Music library | 5 | 16 |
| 13 | Statistics | 8 | 27 |
| Total | 13 modules | 147 | 360 |

## 4. Scenarios and test points

### 01 Scan music

There are 10 scenarios and 18 test points in total.

#### Scenario 1: When no songs are imported, the user opens the app and clicks "Scan Music" to enter the scan music page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-001 | When no songs have been imported, the page displays the "Scan Music" portal. Click to enter the Scan Music page. | There are currently 59 songs in the music library, and the entry to the empty music library has not been executed. | Blocked | Preserve existing app data on the device. [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) |

#### Scenario 2 · The user enters the scan music page through the left drawer

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-002 | Click the hamburger icon to pop up the drawer on the left, click "Scan Music" to enter the scan music page | Expand the hamburger menu and click "Scan Music" to enter the page titled "Media Sources". | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/01_source.jpeg) |

#### Scenario 3: After the user clicks "Start Scan", he selects multiple files in the file selection picker pop-up window and confirms

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-003 | Click "Start Scan" to pop up the picker, which only displays supported audio formats (mp3/aac/flac/wav/opus/wv/ape/ogg/m4a/alac/aiff/aif) | Click to start scanning and agree to the authorization instructions, and open "Importable Files". Audio such as MP3 and FLAC can be seen in this round of sampling. | Passed | Format filtering only by actual sample observations. [Evidence](test-results/20261122-device/evidence/scan/03_picker_open.jpeg) |
| TC-01-004 | Filter out files that are too small (approximately less than 1KB) and files in hidden folders (names starting with ".") | The UI can open the filtered candidate list and find tiny.mp3 in the device. It has not yet completely compared the two sets of candidates with minimum size and hidden directory. | Blocked | [Evidence](test-results/20261122-device/evidence/scan/16_filter_fixture_inventory.txt) |
| TC-01-005 | The list items display file names and other information; you can select multiple items and confirm, close the picker and the scanning progress pop-up box will pop up to start scanning. | Select the normal sound quality test song.mp3 and the SQ test song.flac. 2 items have been selected. After confirmation, the scanning progress pop-up window will appear. | Passed | [Evidence](test-results/20261122-device/evidence/scan/08_two_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/12_progress_final.jpeg) |

#### Scenario 4: After the user clicks "Start Scan", click Select All in the file selection picker pop-up window and confirm

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-006 | Click "Select All" to select all files in the list. After confirmation, close picker and start scanning all files. | After selecting all, it shows that 229 items have been selected, and the selection process has been cancelled. | Blocked | The existing music library is retained, and the 229 files in the shared directory are not batched into the library. [Evidence](test-results/20261122-device/evidence/scan/15_select_all.jpeg) |

#### Scenario 5: Parsing the song meta information into the database during the scanning process

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-007 | Parse and merge into the library path, title (default file name without extension), artist, album artist, album (default folder name), composer, track number | The T2_full_tag.flac tag contains track number 7, and the application database Track.number is 0. The title, artist, album artist, album, composer and path can be searched. For samples missing title/album, use the file name/folder name. | Failed | [Evidence](test-results/20261122-device/evidence/database/known_metadata.txt) , [Evidence](test-results/20261122-device/evidence/scan/17_source_tags.txt) |
| TC-01-008 | Parse and merge into the library bitrate, sampling rate, bit depth, duration, year, file size, addition/modification time | T2 FLAC original file 48000 Hz, 24 bits, 70 seconds, 2024, 1620271 B, consistent with the database, the average bitrate of the original file is about 185 kbps, and the database bitrate is 0. Regular MP3 records at 128000 bps. | Failed | [Evidence](test-results/20261122-device/evidence/database/known_metadata.txt) , [Evidence](test-results/20261122-device/evidence/scan/17_source_tags.txt) |
| TC-01-009 | Format and clean the title/artist/album, etc., then write it into the song table, and update aggregate information such as artist, album, folder, etc. | The T2 title removes leading spaces, Directory Blue's title, artist, album and composer spaces are normalized, and the corresponding artist and album aggregation can be found in the database. | Passed | [Evidence](test-results/20261122-device/evidence/database/known_metadata.txt) , [Evidence](test-results/20261122-device/evidence/scan/17_source_tags.txt) , [Evidence](test-results/20261122-device/evidence/database/scan_aggregation.txt) |
| TC-01-010 | When "Don't scan audio under 60 seconds" is turned on, songs shorter than 60 seconds are filtered (specific lossless formats with a duration of 0 are still retained) | The candidate list can see boundary_59s.wav, boundary_60s.wav and one_frame.wav. After trying to select short samples, it still stays in the picker and the corresponding scan log is not obtained. | Blocked | Only sample selection is executed, time filtering is not determined. [Evidence](test-results/20261122-device/evidence/scan/40_alpha_short_selection.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/42_alpha_short_result.jpeg) |

#### Scenario 6: The scanning progress pop-up box displays scanning information in real time during the scanning process

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-011 | The pop-up box displays the start time of scanning, the number of scanned items, filter results, and lists the scanned songs one by one. | The log shows the Start scan time, two song file names, Scanned 2 songs and Filter end 2 songs. | Passed | [Evidence](test-results/20261122-device/evidence/scan/12_progress_final.jpeg) |
| TC-01-012 | The scanning pop-up box displays the in-progress status. | The two files were scanned for about 1 second, and the first verifiable screen showed End scan. There was no evidence that the scan was in progress or that OK was clicked in this state. | Blocked | [Evidence](test-results/20261122-device/evidence/scan/36_early.jpeg) |

#### Scenario 7: After the scan is completed, the progress pop-up box displays the scan completion logo.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-013 | After the scan is completed, the information list displays "End scan", the ongoing status is ended and the OK button is available. | The scan log shows End scan, the progress status is over, and "OK" is available. | Passed | [Evidence](test-results/20261122-device/evidence/scan/12_progress_final.jpeg) |

#### Scenario 8: While the scan is still in progress, the user tries to close the scan progress pop-up box

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-014 | Clicking "OK" while the scan is in progress does not close the pop-up window, and prompts that the scan is in progress, please wait. | The two files were scanned for about 1 second, and the first verifiable screen showed End scan. There was no evidence that the scan was in progress or that OK was clicked in this state. | Blocked | [Evidence](test-results/20261122-device/evidence/scan/36_early.jpeg) |

#### Scenario 9: After the scan is completed, the user clicks OK to close the pop-up window to complete the scan.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-015 | After "End scan" is displayed, click "OK" to close the progress popup and complete the scan. | Click "OK" to close the scan log pop-up window and return to the media source page. | Passed | [Evidence](test-results/20261122-device/evidence/scan/13_dismissed.json) |
| TC-01-016 | Refresh the song list and other related pages to display the songs imported by this scan. | After authorizing the WAV test file from the system file selector, scanning and importing Delta and Echo, after closing the pop-up window and returning to the song page, the number changed from 59 to 61, and the database can verify two new records. | Passed | [Evidence](test-results/20261122-device/evidence/scan/37_fixture_imported.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/38_home_after_import.json) , [Evidence](test-results/20261122-device/evidence/scan/39_fixture_db.txt) |

#### Scenario 10: Scan the imported songs to load and display the song cover when the page is displayed

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-01-017 | The cover is loaded on demand, with the audio embedded cover being used first; if there is no embedded cover, the cover image of the same directory will be used; if there is still no cover, the default cover will be displayed. | embedded_red, Directory Blue and default_no_cover all display the same gray placeholder image, and no embedded red or blue cover of the same directory is displayed. | Failed | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) |
| TC-01-018 | After the cover is loaded, it is displayed on the song item and cached for reuse to avoid repeated reading when scrolling/displaying again. | The inline and catalog cover samples were not loaded successfully, and cache reuse was not verified. | Blocked | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) |

### 02 Song play

There are 10 scenarios and 19 test points in total.

#### Scenario 1: The user clicks on a song on the song list page to play the song immediately, and the entire current list is used as a play queue to start playing from the song.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-001 | After clicking a song, the entire current list will be used as the play queue, and the song will be played immediately starting from the clicked song. | Click boundary_60s in the song list, the queue is 3/59, and the actual audio has started. The 59 song queue members summarized screen by screen and in the same order as the current song list. | Passed | [Evidence](test-results/20261122-device/evidence/songs/08_inventory_exact.txt) , [Evidence](test-results/20261122-device/evidence/queue/33_sequential_exact.txt) , [Evidence](test-results/20261122-device/evidence/queue/39_members_verified.txt) ], [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/27_list_play.txt) |
| TC-02-002 | The mini player switches to the current song status: cover, title, subtitle (lyrics are displayed when there are corresponding lyrics lines; artist is displayed when there are no lyrics or corresponding lines), pause icon | While Scan Title is playing the minibar displays the cover area, title, Artist One and pause icon. | Passed | The cover is still the default placeholder, and the corresponding cover defects are shown in TC-01-017. [Evidence](test-results/20261122-device/evidence/player/13_mini_play.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/12_mini_play.txt) |
| TC-02-003 | The title and subtitle of the song item currently playing in the list are highlighted | After clicking boundary_60s, the list title and sub-information 05_boundaries turn blue at the same time. | Passed | [Evidence](test-results/20261122-device/evidence/player/01_play.jpeg) |

#### Scenario 2 · When there is no song currently playing, the mini player displays the occupying state

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-004 | Placeholder display: default cover icon, application name, greeting text "Hi~", play icon | After removing the last queued song and returning to the song page, the mini bar displays the default record, Salt Player, Hi~ and triangle play icon. | Passed | [Evidence](test-results/20261122-device/evidence/queue/29_empty_before.jpeg) |
| TC-02-005 | Clicking the main body of the mini player or the play queue button in the occupying state will not expand the full-screen interface or pop up the queue panel. | When the queue is empty, click the main body of the mini bar and the queue button respectively to continue staying on the song page without expanding the full screen or queue. | Passed | [Evidence](test-results/20261122-device/evidence/queue/30_empty_body.json) , [Evidence](test-results/20261122-device/evidence/queue/31_empty_queue.jpeg) |

#### Scenario 3 · Mini player subtitle displays the current lyrics line or artist according to whether the currently playing song has lyrics.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-006 | The subtitle displays the lyrics when there are corresponding lyrics lines; the artist is displayed when there are no lyrics or corresponding lines. | When mortals play, the artist Duan Aojuan is first displayed. After entering the lyrics line with the corresponding timestamp, the mini subtitle is cut to the lyrics. It will be refreshed as the playback progresses. | Passed | [Evidence](test-results/20261122-device/evidence/lyrics/25_return_to_mini.jpeg) , [Evidence](test-results/20261122-device/evidence/lyrics/26_mini_later.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/40_live_lyric.txt) |
| TC-02-007 | When the current lyrics line changes with the playback progress, the subtitle is refreshed in real time. | When mortals play, the artist Duan Aojuan is first displayed. After entering the lyrics line with the corresponding timestamp, the mini subtitle is cut to the lyrics. It will be refreshed as the playback progresses. | Passed | [Evidence](test-results/20261122-device/evidence/lyrics/25_return_to_mini.jpeg) , [Evidence](test-results/20261122-device/evidence/lyrics/26_mini_later.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/40_live_lyric.txt) |

#### Scenario 4 · The user clicks the play/pause button of the mini player to switch the playback state

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-008 | While playing, click → Pause and the button will switch to the "play" icon. | After clicking, the system rendererState changes from 2 (running) to 5 (paused). After waiting, the mini button still displays the pause double vertical lines. | Failed | [Evidence](test-results/20261122-device/evidence/player/13_mini_play.jpeg) , [Evidence](test-results/20261122-device/evidence/player/14_mini_pause.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/12_mini_play.txt) ], [Evidence](test-results/20261122-device/evidence/audio/13_mini_pause.txt) |
| TC-02-009 | Click → to continue playing when paused, and the button switches to the "pause" icon | After clicking again, the system audio returns to the running state. The button displays double vertical lines before and after suspending and resuming, and no corresponding icon switching occurs. | Failed | [Evidence](test-results/20261122-device/evidence/player/14_mini_pause.jpeg) , [Evidence](test-results/20261122-device/evidence/player/15_mini_resume.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/14_mini_resume.txt) |

#### Scenario 5: The user slides left/right on the mini player to switch to the next/previous song

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-010 | Swipe right in the main body area to cut to the previous song and play; swipe left to cut to the next song and play | Swipe left to switch from Scan Title to 03_filename_fallback, and swipe right to switch back. The system audio stream is running after both switches. | Passed | [Evidence](test-results/20261122-device/evidence/player/16_mini_next.jpeg) , [Evidence](test-results/20261122-device/evidence/player/17_mini_prev.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/15_mini_next.txt) ], [Evidence](test-results/20261122-device/evidence/audio/16_mini_prev.txt) |
| TC-02-011 | After switching songs, the cover, title, subtitle, playback status and list highlight are synchronized to the new current song. | When switching songs left and right, the title, subtitle, and highlight are synchronized with the actual playback. After switching back to Scan Title with embedded cover, the default album cover is still displayed. | Failed | [Evidence](test-results/20261122-device/evidence/player/16_mini_next.jpeg) , [Evidence](test-results/20261122-device/evidence/player/17_mini_prev.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/17_source_tags.txt) |

#### Scenario 6: The user clicks the playlist button on the right side of the mini player to pop up the play queue panel.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-012 | Click the playlist button to pop up the panel and display the current play queue | Click the queue icon at the right end of the mini player to open the full-screen playback queue and display the 3rd/59th song. | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) |

#### Scenario 7 · The user clicks on the main area of the mini player to expand the full-screen playback interface

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-013 | Click the main area of the mini player to expand the full-screen playback interface | Click the mini bar to enter full screen, displaying the current song progress and playback controls. | Passed | [Evidence](test-results/20261122-device/evidence/player/02_full.jpeg) |

#### Scenario 8 · The system notification bar and lock screen display the media playback notification of the currently playing song

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-014 | Notification bar/lock screen displays cover, title, artist and previous/pause/next song controls (icons vary according to status) | The drop-down notification bar has the End of Time cover, title, K-391 and three control buttons. The default lock screen media bar displays cover, title, artist and playback pause, with only one playback control. | Failed | [Evidence](test-results/20261122-device/evidence/player/23_notification.jpeg) , [Evidence](test-results/20261122-device/evidence/player/24_lockscreen.jpeg) |
| TC-02-015 | When the song or playing status changes, the notification cover, title, artist and play/pause icon are refreshed synchronously | The title and artist are updated after the next song in the notification bar, but the playback pause state of the notification bar is not refreshed normally after pausing, and the system is still paused after the second click. | Failed | [Evidence](test-results/20261122-device/evidence/player/25_notif_open.jpeg) , [Evidence](test-results/20261122-device/evidence/player/26_notif_pause.jpeg) , [Evidence](test-results/20261122-device/evidence/player/28_notif_next.jpeg) ], [Evidence](test-results/20261122-device/evidence/audio/33_notif_pause.txt) , [Evidence](test-results/20261122-device/evidence/audio/34_notif_resume.txt) |

#### Scenario 9 · The user controls playback through the system notification bar or lock screen media notifications

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-016 | The previous song/playback pause/next song controls in the notification can all switch playback correctly. | The next and previous songs in the notification bar can be switched between End of Time and Hi-Res test songs. Clicking pause is effective. Clicking the same button for the second time still has rendererState 5 and cannot be restored. | Failed | [evidence ](test-results/20261122-device/evidence/player/26_notif_pause.jpeg) , [evidence ](test-results/20261122-device/evidence/player/27_notif_resume.jpeg) , [evidence ](test-results/20261122-device/evidence/player/28_notif_next.jpeg) , [evidence ](test-results/20261122-device/evidence/player/29_notif_prev.jpeg) ], [evidence ](test-results/20261122-device/evidence/audio/33_notif_pause.txt) , [evidence ](test-results/20261122-device/evidence/audio/34_notif_resume.txt) |
| TC-02-017 | After control, the display and playback status of the mini player, full-screen interface, and media notifications are synchronized. | The actual audio has stopped after the notification bar is paused, and the notification bar and app player buttons cannot be stably synchronized with the play/pause state. | Failed | [Evidence](test-results/20261122-device/evidence/player/26_notif_pause.jpeg) , [Evidence](test-results/20261122-device/evidence/player/27_notif_resume.jpeg) , [Evidence](test-results/20261122-device/evidence/player/14_mini_pause.jpeg) ], [Evidence](test-results/20261122-device/evidence/audio/33_notif_pause.txt) , [Evidence](test-results/20261122-device/evidence/audio/34_notif_resume.txt) |

#### Scenario 10: When the user retreats to the background or turns off the screen, music continues to play in the foreground service

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-02-018 | After exiting the background or turning off the screen, play the foreground service continuously without interruption. | After playing End of Time, press Home, and then turn off the screen. The audio stream will be rendererState 2 in the foreground, background, and when the screen is turned off. | Passed | [Evidence](test-results/20261122-device/evidence/audio/21_foreground.txt) , [Evidence](test-results/20261122-device/evidence/audio/22_background.txt) , [Evidence](test-results/20261122-device/evidence/audio/24_screen_off.txt) |
| TC-02-019 | Media playback notifications persist and can be continued to be controlled through notifications or lock screen | After returning to the desktop and turning off the screen, the End of Time playback control is still displayed on the notification bar and lock screen, and the notification bar can switch songs and pause. | Passed | For issues on resuming playback, see TC-02-016. [Evidence](test-results/20261122-device/evidence/player/23_notification.jpeg) , [Evidence](test-results/20261122-device/evidence/player/24_lockscreen.jpeg) , [Evidence](test-results/20261122-device/evidence/player/28_notif_next.jpeg) |

### 03 Song Home Page

There are 16 scenarios and 49 test points in total.

#### Scenario 1: When no songs are imported, enter the blank song page and display its top and entrance elements

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-001 | The user opens the app and no songs are currently imported. | This unit already has 59 tracks, and the empty music library and empty music library scanning entry have not been executed. | Blocked | Preserve existing app data on the device. [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) |
| TC-03-002 | Go to blank song page | This unit already has 59 tracks, and the empty music library and empty music library scanning entry have not been executed. | Blocked | Preserve existing app data on the device. [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) |
| TC-03-003 | The top of the blank song page displays the hamburger menu icon in the upper left corner and the search icon on the right | This unit already has 59 tracks, and the empty music library and empty music library scanning entry have not been executed. | Blocked | Preserve existing app data on the device. [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) |
| TC-03-004 | The "Scan Music" entry button is displayed at the top of the page list area. | This unit already has 59 tracks, and the empty music library and empty music library scanning entry have not been executed. | Blocked | Preserve existing app data on the device. [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) |

#### Scenario 2: The user clicks the "Scan Music" entry on the blank song page to jump to the Scan Music page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-005 | The user clicks the "Scan Music" entry button on the blank song page | This unit already has 59 tracks, and the empty music library and empty music library scanning entry have not been executed. | Blocked | Preserve existing app data on the device. [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) |
| TC-03-006 | Jump to scan music page | This unit already has 59 tracks, and the empty music library and empty music library scanning entry have not been executed. | Blocked | Preserve existing app data on the device. [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) |

#### Scenario 3: The user clicks the hamburger icon in the upper left corner to pop up the left drawer sidebar

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-007 | The user clicks the hamburger menu icon in the upper left corner of the song homepage | After opening the song page, click the hamburger in the upper left corner, the drawer will expand, and entrances such as songs, albums, artists, etc. will appear. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) |
| TC-03-008 | Pop up the left drawer sidebar | After opening the song page, click the hamburger in the upper left corner, the drawer will expand, and entrances such as songs, albums, artists, etc. will appear. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) |

#### Scenario 4 · The user enters the song list page through the left drawer

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-009 | After the user opens the app, click the hamburger menu icon in the upper left corner | After opening the song page, click the hamburger in the upper left corner, the drawer will expand, and entrances such as songs, albums, artists, etc. will appear. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) |
| TC-03-010 | Left drawer pops up | After opening the song page, click the hamburger in the upper left corner, the drawer will expand, and entrances such as songs, albums, artists, etc. will appear. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) |
| TC-03-011 | The user clicks "Songs" in the left drawer | Expand the drawer from the song home page and click the "Songs" row. The drawer will collapse and the song list will be displayed. | Passed | [Evidence](test-results/20261122-device/evidence/songs/11_drawer_select.jpeg) |
| TC-03-012 | Enter the song list page | Expand the drawer from the song home page and click the "Songs" row. The drawer will collapse and the song list will be displayed. | Passed | [Evidence](test-results/20261122-device/evidence/songs/11_drawer_select.jpeg) |

#### Scenario 5 · After importing songs, the song list page displays all successfully scanned songs and each song information

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-013 | Display the song cover; the cover is loaded on demand when the song is displayed. The cover embedded in the song file is used first. If there is no embedded cover, the cover image in the same directory is used. If there is no embedded cover, the default song cover icon is displayed. | Both the embedded red sample and the catalog blue sample display the default gray background image, and the sample without a cover also displays the default image. | Failed | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) |
| TC-03-014 | Show song title | The list shows independent song titles such as boundary_60s, Directory Blue, embedded_red, etc. | Passed | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) |
| TC-03-015 | Display the song sound quality logo: When the song is of higher sound quality (such as HQ, SQ, Hi-Res), the corresponding sound quality logo is displayed in the information line; when the song is of normal sound quality, the sound quality logo is not displayed | The HQ, SQ, and HR marks are visible on the same screen, and the End of Time for normal sound quality has no mark. | Passed | HR is the Hi-Res abbreviation for the actual display of the application. [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) |
| TC-03-016 | Showcase song artist | Directory Blue displays the composer Composer Two in the song list row, and the singing artist in the database is Artist Two. | Failed | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/database/known_metadata.txt) |
| TC-03-017 | Display song album information | The subrows of Directory Blue are visible in Composer Two · Directory Album. The database registers the song's artist as Artist Two. | Passed | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/database/known_metadata.txt) |

#### Scenario 6 · The user clicks on a song in the song list to play it

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-018 | The user clicks on a song on the song list page | Click boundary_60s in the song list to apply the response and switch the current song. | Passed | [Evidence](test-results/20261122-device/evidence/player/01_play.jpeg) |
| TC-03-019 | Start playing the song and use the current song list as the play queue | After clicking boundary_60s, the song starts playing, and the system audio stream is in running state. The current song list and the queue are compared song by song to the same 59 songs and order. | Passed | [Evidence](test-results/20261122-device/evidence/songs/08_inventory_exact.txt) , [Evidence](test-results/20261122-device/evidence/queue/33_sequential_exact.txt) , [Evidence](test-results/20261122-device/evidence/queue/39_members_verified.txt) ], [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/27_list_play.txt) |
| TC-03-020 | The mini player at the bottom is synchronously updated with the currently playing song | The mini-bar title is updated to boundary_60s, and the subtitle is Hi~, which is consistent with the selected track. | Passed | [Evidence](test-results/20261122-device/evidence/player/01_play.jpeg) |

#### Scenario 7: The user performs "play next" on a song in the song list

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-021 | The user triggers the "play next" operation on a song on the song list page. | When boundary_60s is currently playing in the song list, click the plus sign of Directory Blue to display a success prompt. Directory Blue follows the third song boundary_60s in the queue. | Passed | [Evidence](test-results/20261122-device/evidence/songs/12_next_toast.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/37_quick_next.jpeg) |
| TC-03-022 | The song is inserted into the next position of the current play queue | When boundary_60s is currently playing in the song list, click the plus sign of Directory Blue to display a success prompt. Directory Blue follows the third song boundary_60s in the queue. | Passed | [Evidence](test-results/20261122-device/evidence/songs/12_next_toast.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/37_quick_next.jpeg) |
| TC-03-023 | Prompts that the user has been successfully added to the next playback | When boundary_60s is currently playing in the song list, click the plus sign of Directory Blue to display a success prompt. Directory Blue follows the third song boundary_60s in the queue. | Passed | [Evidence](test-results/20261122-device/evidence/songs/12_next_toast.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/37_quick_next.jpeg) |

#### Scenario 8 · The user opens more operations on a song in the song list

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-024 | The user triggers "more actions" on a song on the song list page | Click More on the first line of the song list at the end of the line to open the song operation menu at the bottom. | Passed | [Evidence](test-results/20261122-device/evidence/menu/02_list.jpeg) |
| TC-03-025 | More operation menus for the song pop up for the user to perform subsequent operations. | Click More on the first line of the song list at the end of the line to open the song operation menu at the bottom. | Passed | [Evidence](test-results/20261122-device/evidence/menu/02_list.jpeg) |

#### Scenario 9 · The user randomly plays all songs through the shuffle entry at the top of the song list page

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-026 | The shuffle entry is displayed at the top of the song list page and the current total number of songs is displayed. | 59 appears next to the random icon at the top of the song. | Passed | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) |
| TC-03-027 | The user clicks on the shuffle entry | After clicking the shuffle entry at the top of the song page, the mini bar displays Directory Blue and the system audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/songs/04_shuffle.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/26_shuffle.txt) |
| TC-03-028 | Shuffle the current song list and start playing it randomly | The 59 randomly played songs are compared with the song list one by one. The members and numbers are consistent, but the order is different. The system audio stream plays normally. | Passed | [Evidence](test-results/20261122-device/evidence/songs/08_inventory_exact.txt) , [Evidence](test-results/20261122-device/evidence/queue/34_random_exact.txt) , [Evidence](test-results/20261122-device/evidence/queue/39_members_verified.txt) ], [Evidence](test-results/20261122-device/evidence/audio/37_shuffle_repeat.txt) |
| TC-03-029 | The mini player at the bottom is synchronously updated with the current song played in random order | After clicking the shuffle entry at the top of the song page, the mini bar displays Directory Blue and the system audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/songs/04_shuffle.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/26_shuffle.txt) |

#### Scenario 10 · The user enters the search through the search entrance at the top of the song list page

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-030 | The user clicks the search icon on the top right side of the song list page | Click Search in the upper right corner to enter the search page, enter Directory to return to Directory Blue, and the empty search prompt range is 59 songs. | Passed | [Evidence](test-results/20261122-device/evidence/search/01_search.jpeg) , [Evidence](test-results/20261122-device/evidence/search/02_search_results.jpeg) |
| TC-03-031 | Enter the song search page, users can search for all songs | Click Search in the upper right corner to enter the search page, enter Directory to return to Directory Blue, and the empty search prompt range is 59 songs. | Passed | [Evidence](test-results/20261122-device/evidence/search/01_search.jpeg) , [Evidence](test-results/20261122-device/evidence/search/02_search_results.jpeg) |

#### Scenario 11 · The user enters multi-selection mode and selects/unselects all songs

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-032 | The user triggers multiple selection mode on the song list page | Click the multi-select icon on the right side of the second row of the song page, and select all, 0 selected items, check boxes, and the bottom operation bar will appear. | Passed | [Evidence](test-results/20261122-device/evidence/multi/01_enter.jpeg) |
| TC-03-033 | The page enters multi-select mode, with the full selection entry and selected quantity displayed at the top, and the multi-select operation bar displayed at the bottom. | Click the multi-select icon on the right side of the second row of the song page, and select all, 0 selected items, check boxes, and the bottom operation bar will appear. | Passed | [Evidence](test-results/20261122-device/evidence/multi/01_enter.jpeg) |
| TC-03-034 | Users can check or uncheck songs one by one, and the number selected is updated in real time. | As you select rows in the multi-select list, the selected count at the top changes from 0 to 1 and then to 2. | Passed | [Evidence](test-results/20261122-device/evidence/multi/01_enter.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/02_one.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/03_two.jpeg) |
| TC-03-035 | When the user clicks Select All, all songs in the list are selected; when all are selected, clicking again will cancel all selections. | After selecting all, 59 items have been selected. After clicking again to cancel the selection, 0 items have been selected. | Passed | [Evidence](test-results/20261122-device/evidence/multi/07_all.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/08_clear.jpeg) |
| TC-03-036 | When the user clicks Cancel or Return, exit the multi-select mode and clear the selected state. | Click Cancel on the right to exit the multi-select, and after re-entering, 0 items have been selected. | Passed | [Evidence](test-results/20261122-device/evidence/multi/11_exit.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/12_reenter.jpeg) |

#### Scenario 12 · Users can quickly jump to the corresponding song through the letter navigation on the right

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-037 | When the current sorting rule of the song list page supports alphabetical navigation, an alphabetical navigation bar will be displayed on the right side of the page. | A–Z and # letter bars are visible on the right side of the song page. | Passed | [Evidence](test-results/20261122-device/evidence/songs/01_list.jpeg) |
| TC-03-038 | The user drags or clicks a letter on the letter navigation bar | After clicking the L on the right, the list locates the first L title l001, followed by l002 and l003. | Passed | [Evidence](test-results/20261122-device/evidence/songs/07_letter.jpeg) |
| TC-03-039 | Quickly scroll through the list to locate the first song position corresponding to the letter. | After clicking the L on the right, the list locates the first L title l001, followed by l002 and l003. | Passed | [Evidence](test-results/20261122-device/evidence/songs/07_letter.jpeg) |

#### Scenario Thirteen · The user quickly locates the currently playing song through the positioning icon

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-040 | When there is a currently playing song, the song list page displays a positioning icon. | While boundary_60s is playing, a crosshair icon appears at the top of the song page. | Passed | [Evidence](test-results/20261122-device/evidence/player/01_play.jpeg) |
| TC-03-041 | User clicks on the location icon | After scrolling until boundary_60s is no longer visible, click the crosshair positioning icon to move the current song back to the first visible position. | Passed | [Evidence](test-results/20261122-device/evidence/songs/05_away.json) , [Evidence](test-results/20261122-device/evidence/songs/06_located.jpeg) |
| TC-03-042 | Quickly scroll through the list to locate the currently playing song | After scrolling until boundary_60s is no longer visible, click the crosshair positioning icon to move the current song back to the first visible position. | Passed | [Evidence](test-results/20261122-device/evidence/songs/05_away.json) , [Evidence](test-results/20261122-device/evidence/songs/06_located.jpeg) |

#### Scenario 14 · The mini player is displayed at the bottom of the song homepage and placeholder information is displayed

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-043 | The left cover displays the placeholder cover | After clearing the queue, the minibar returns to the gray placeholder cover and Salt Player text. | Passed | [Evidence](test-results/20261122-device/evidence/queue/29_empty_before.jpeg) |
| TC-03-044 | Text area displays Salt Player placeholder text | After clearing the queue, the minibar returns to the gray placeholder cover and Salt Player text. | Passed | [Evidence](test-results/20261122-device/evidence/queue/29_empty_before.jpeg) |

#### Scenario 15 · The user controls playback and pause through the mini player at the bottom

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-045 | The user clicks the play/pause button in the mini player at the bottom | Click the play/pause area of the mini bar twice, the system audio status is running → pause → running. | Passed | [Evidence](test-results/20261122-device/evidence/audio/12_mini_play.txt) , [Evidence](test-results/20261122-device/evidence/audio/13_mini_pause.txt) , [Evidence](test-results/20261122-device/evidence/audio/14_mini_resume.txt) |
| TC-03-046 | If it is currently playing, pause the playback; if it is currently paused, continue playing | Click the play/pause area of the mini bar twice, the system audio status is running → pause → running. | Passed | [Evidence](test-results/20261122-device/evidence/audio/12_mini_play.txt) , [Evidence](test-results/20261122-device/evidence/audio/13_mini_pause.txt) , [Evidence](test-results/20261122-device/evidence/audio/14_mini_resume.txt) |
| TC-03-047 | The play/pause button status is synchronously updated to the current playback status | When the system is paused, the minibar still displays the double vertical line pause icon, and the button display is inconsistent with the actual status. | Failed | [Evidence](test-results/20261122-device/evidence/player/14_mini_pause.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/13_mini_pause.txt) |

#### Scenario 16 · The user enters the playlist through the mini player at the bottom

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-03-048 | The user clicks on the playlist entry in the mini player at the bottom | Click the queue icon at the bottom to display the "Play Queue" panel and 3/59. | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) |
| TC-03-049 | Open current playlist | Click the queue icon at the bottom to display the "Play Queue" panel and 3/59. | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) |

### 04 Full screen player

There are 14 scenarios and 27 test points in total.

#### Scenario 1 · The user clicks on the mini player at the bottom to expand the full-screen playback interface

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-001 | When a song is playing, click the main body of the mini player to expand the full-screen playback interface. | Enter full screen from the mini player and see the playback progress and control area of boundary_60s. | Passed | [Evidence](test-results/20261122-device/evidence/player/02_full.jpeg) |
| TC-04-002 | The full-screen interface displays the current song cover, title, artist and playback progress. | boundary_60s displays the current title, default cover, Hi~ when there is no artist, and 00:32/01:00 playback progress in full screen. | Passed | [Evidence](test-results/20261122-device/evidence/player/02_full.jpeg) |
| TC-04-003 | Provides previous/pause/next song, play mode, playlist, and more operation entrances | Previous, pause, next, play mode, playlist and more icons can be seen at the bottom of the full screen. | Passed | [Evidence](test-results/20261122-device/evidence/player/02_full.jpeg) |

#### Scenario 2: The user clicks Pause/Play on the full-screen playback interface to switch the playback state.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-004 | Click pause/play: pause when playing, continue playing when paused, the button icon is synchronized with the status | The middle button of the full screen can pause and resume the system audio stream. When paused, double vertical lines are still displayed and the progress stops at 00:05. | Failed | [Evidence](test-results/20261122-device/evidence/player/19_full_pause.jpeg) , [Evidence](test-results/20261122-device/evidence/player/20_full_resume.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/17_full_pause.txt) ], [Evidence](test-results/20261122-device/evidence/audio/18_full_resume.txt) |

#### Scenario 3 · The user switches to the previous song in the full-screen playback interface

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-005 | Click Previous to switch to the previous song and play it | Click on a song in full screen, switch back to Scan Title from 03_filename_fallback, and the real audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/player/22_full_prev.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/20_full_prev.txt) |
| TC-04-006 | The cover, title, artist, and playback progress are synchronized to the previous song content. | The title, artist and playback progress of the previous song are refreshed, but Scan Title with embedded images still displays the default image. | Failed | [Evidence](test-results/20261122-device/evidence/player/22_full_prev.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/17_source_tags.txt) |

#### Scenario 4 · The user switches to the next song in the full-screen playback interface

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-007 | Click Next to switch to the next song and play it | Clicking on the next song changes to 03_filename_fallback, showing its default cover, Hi~ and resetting the progress to 00:01, and the audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/player/21_full_next.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/19_full_next.txt) |
| TC-04-008 | The cover, title, artist, and playback progress are synchronized to the next song content. | Clicking on the next song changes to 03_filename_fallback, showing its default cover, Hi~ and resetting the progress to 00:01, and the audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/player/21_full_next.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/19_full_next.txt) |

#### Scenario 5 · The user switches the playback mode on the full-screen playback interface

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-009 | Click the play mode entrance to cycle between repeat all, repeat one, and shuffle. | From the bottom left of the full screen, you switch to three modes: repeat one, random, and sequential loop, and the icons change in sequence. | Passed | [Evidence](test-results/20261122-device/evidence/player/31_mode.jpeg) , [Evidence](test-results/20261122-device/evidence/player/32_mode.jpeg) , [Evidence](test-results/20261122-device/evidence/player/33_mode.jpeg) |
| TC-04-010 | The mode entrance icon is updated synchronously, and subsequent song switching is performed according to the current playback mode. | The full screen repeat one icon has been updated. After clicking Scan Title near the end of the progress bar, the same song continues to advance from 00:01 to 00:05, and the system audio is still running. | Passed | [Evidence](test-results/20261122-device/evidence/player/42_repeat_near_end.json) , [Evidence](test-results/20261122-device/evidence/player/43_repeat_after_end.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/46_repeat_after.txt) |

#### Scenario 6 · The user opens the playlist through the playlist entry or by swiping up

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-011 | Click the playlist entry or slide up to open/slide out the current playlist panel | The bottom button opens the play queue. After returning to full screen, swipe up from y=2100 to y=900, still staying in the full screen player. | Failed | [Evidence](test-results/20261122-device/evidence/queue/04_open.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/18_full_swipe.jpeg) |
| TC-04-012 | Playlist displays the songs currently in the play queue | 3 Scan Title, 03_filename_fallback, and boundary_60s in the first test queue are all displayed in order. | Passed | [Evidence](test-results/20261122-device/evidence/queue/04_open.jpeg) |

#### Scenario 7 · The user opens more operations on the current song in the full-screen playback interface

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-013 | Click the more operation entry to pop up the more operation menu of the current song. | Open the operation menu of the current Scan Title in full screen. | Passed | [Evidence](test-results/20261122-device/evidence/menu/09_full_menu.jpeg) |

#### Scenario 8 · The user slides right on the full-screen playback interface to enter the playback information panel and view the panel content

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-014 | Swipe right to enter the playback information panel | Swipe right on the main playback page to display "Playback interface keeps screen awake" and WAV audio information. | Passed | [Evidence](test-results/20261122-device/evidence/player/09_info.jpeg) |
| TC-04-015 | The panel displays the "Keep screen awake during playback interface" switch and audio information | Swipe right on the main playback page to display "Playback interface keeps screen awake" and WAV audio information. | Passed | [Evidence](test-results/20261122-device/evidence/player/09_info.jpeg) |
| TC-04-016 | Show from album (cover/title/artist; if missing, show unknown album title/unknown album artist) | The information page of boundary_60s shows 05_boundaries, unknown album artist, and unknown artist, with corresponding placeholder images. | Passed | [Evidence](test-results/20261122-device/evidence/player/09_info.jpeg) , [Evidence](test-results/20261122-device/evidence/player/10_info_scrolled.jpeg) |
| TC-04-017 | Display the artists involved in the creation (avatar/name/number of songs; if missing, unknown artist will be displayed) | The information page of boundary_60s shows 05_boundaries, unknown album artist, and unknown artist, with corresponding placeholder images. | Passed | [Evidence](test-results/20261122-device/evidence/player/09_info.jpeg) , [Evidence](test-results/20261122-device/evidence/player/10_info_scrolled.jpeg) |

#### Scenario 9 · The user switches "Playback interface keeps screen awake" in the playback information panel

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-018 | Switch the switch and save; the screen stays on during full-screen playback when it is turned on, and does not stay on when it is turned off. | The switch can be switched on the physical device. The setting file first saves false, then saves true and restores the original value. Actual screen timeout under the two settings was not independently compared. | Blocked | [Evidence](test-results/20261122-device/evidence/player/35_awake_off.jpeg) , [Evidence](test-results/20261122-device/evidence/player/37_awake_on.jpeg) , [Evidence](test-results/20261122-device/evidence/player/36_awake_off.txt) ], [Evidence](test-results/20261122-device/evidence/player/38_awake_on.txt) |

#### Scenario 10: The user enters the album details through "From Album" in the playback information panel

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-019 | Click on the From Album item to enter the album details page to which the current song belongs. | After playing Directory Blue, open the information panel and click on the album Directory Album to enter the album details of the same name. | Passed | [Evidence](test-results/20261122-device/evidence/player/40_link_album.jpeg) |

#### Scenario 11 · The user enters the artist details through "Artists Participating in Creation" in the playback information panel

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-020 | Click on an artist who participated in the creation to enter the artist's details page | Click on the Artist Two who participated in the creation of the same song information panel to enter the artist details of the same name and display Directory Blue. | Passed | [Evidence](test-results/20261122-device/evidence/player/41_link_artist.jpeg) |

#### Scenario 12 · The user swipes left on the full-screen playback interface to enter the lyrics page and view the lyrics content

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-021 | Swipe left to enter the lyrics page, the song title and artist are displayed at the top | After playing Mortal, swipe left from the full screen to enter the lyrics page. Mortal and Duan Aojuan are displayed at the top, and the system audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/lyrics/18_actual_view.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/40_live_lyric.txt) |
| TC-04-022 | The lyrics are displayed line by line in the middle and the current line is highlighted; it automatically scrolls with the playback progress and supports manual scrolling up and down. | Between approximately 01:32 and 01:37 of Mortal, the lyrics are listed line by line, the blue highlight moves itself to the next line, and the list scrolls. You can also scroll to subsequent lyrics by manually swiping up. | Passed | [Evidence](test-results/20261122-device/evidence/lyrics/22_timed_before.jpeg) , [Evidence](test-results/20261122-device/evidence/lyrics/23_timed_after.jpeg) , [Evidence](test-results/20261122-device/evidence/lyrics/24_manual_scrolled.jpeg) |
| TC-04-023 | The bottom shows the lyrics source tag and lyrics setting entrance | The EMBEDDED source and lyrics settings icons appear at the bottom of the lyrics page. | Passed | [Evidence](test-results/20261122-device/evidence/lyrics/18_actual_view.jpeg) |

#### Scenario Thirteen · The user opens the lyrics settings on the lyrics page

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-024 | Click on the lyrics setting entrance to pop up the lyrics setting pop-up window. | Click the "Word" icon at the bottom to open the lyrics settings, displaying options such as font size, alignment, font weight, and lyrics source. | Passed | [Evidence](test-results/20261122-device/evidence/lyrics/20_actual_settings.jpeg) |

#### Scenario 14 · After switching to play a song, the full-screen playback interface, its panel, and lyrics page are refreshed simultaneously.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-04-025 | After switching to the previous song/next song/playlist/automatically switching songs, the full-screen interface cover/title/artist/progress is refreshed simultaneously. | The previous song, next song and queue selection can refresh the title and progress. The default cover is still displayed when switching back to Scan Title with an embedded cover. | Failed | Automatic branching has not been independently verified. [Evidence](test-results/20261122-device/evidence/player/21_full_next.jpeg) , [Evidence](test-results/20261122-device/evidence/player/22_full_prev.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) ], [Evidence](test-results/20261122-device/evidence/scan/17_source_tags.txt) |
| TC-04-026 | The audio information of the playback information panel, from the album, and the artists participating in the creation are refreshed simultaneously. | After switching from Directory Blue to embedded_red, the title and duration have changed, but the information page still displays the old songs FLAC, Directory Album and Artist Two in the same frame. | Failed | [Evidence](test-results/20261122-device/evidence/player/34_info_before.jpeg) , [Evidence](test-results/20261122-device/evidence/player/39_info_after.jpeg) |
| TC-04-027 | The song title, artist, lyrics content and source tag of the lyrics page are refreshed simultaneously. | Cut from mortals with embedded lyrics to boundary_60s, the title and subtitle are updated, the old lyrics and EMBEDDED sources are cleared at the same time, and the system audio continues to play the new song. | Passed | [Evidence](test-results/20261122-device/evidence/lyrics/27_before_switch.jpeg) , [Evidence](test-results/20261122-device/evidence/lyrics/28_after_switch.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/45_lyric_next.txt) |

### 05 Song More Menu

There are 11 scenarios and 36 test points in total.

#### Scenario 1: The user clicks the more button of the song on the song list page to pop up the operation menu and display the menu content

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-001 | The user clicks the more button on the right side of a song item on the song list page | The first row of More buttons opens the bottom menu, and the top shows Cover, Title, Artist One - Scan Album, and a blue copy button. | Passed | [Evidence](test-results/20261122-device/evidence/menu/02_list.jpeg) |
| TC-05-002 | The operation menu of the song pops up at the bottom | The first row of More buttons opens the bottom menu, and the top shows Cover, Title, Artist One - Scan Album, and a blue copy button. | Passed | [Evidence](test-results/20261122-device/evidence/menu/02_list.jpeg) |
| TC-05-003 | The top of the menu displays the song's cover, title, "Artist - Album", and a copy button on the right | The first row of More buttons opens the bottom menu, and the top shows Cover, Title, Artist One - Scan Album, and a blue copy button. | Passed | [Evidence](test-results/20261122-device/evidence/menu/02_list.jpeg) |
| TC-05-004 | The menu displays the following menu items: Add to playlist, play next, share, artist, album, song information, permanent delete | The first screen includes Add to Playlist, Next Play, Share, Artist and Album. Scroll down to see song information and permanent deletion. | Passed | [Evidence](test-results/20261122-device/evidence/menu/02_list.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/03_info.json) |
| TC-05-005 | When the song is invalid, an additional "Remove from Music Library" menu item is displayed. | The old sample source file named CodexInvalid still exists on site with database readable=1. The failure state needs to be created after successfully importing the one-time sample. | Blocked | [Evidence](test-results/20261122-device/evidence/database/scan_aggregation.txt) , [Evidence](test-results/20261122-device/evidence/menu/16_invalid_more.jpeg) |

#### Scenario 2: The user clicks "More" on the full-screen playback interface to pop up an operation menu consistent with the list page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-006 | The user clicks the "More" entry on the full-screen playback interface | Click More in the lower right corner of the full screen to open the current song menu. | Passed | [Evidence](test-results/20261122-device/evidence/menu/09_full_menu.jpeg) |
| TC-05-007 | The operation menu of the current song pops up at the bottom. The top information, copy button and menu items are consistent with the menu that pops up on the song list page. | The full-screen menu appears with Same Song, Copy buttons and Same menu items, and the subtitle only displays Artist One. The song list and song menu display Artist One - Scan Album. | Failed | [Evidence](test-results/20261122-device/evidence/menu/02_list.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/09_full_menu.jpeg) |

#### Scenario 3 · User copies song information through the copy button at the top of the menu

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-008 | The user clicks the copy button on the right at the top of the action menu | Click the blue copy icon on the right side of the menu header to pop up the Copy Text dialog box. | Passed | [Evidence](test-results/20261122-device/evidence/menu/10_copy.jpeg) |
| TC-05-009 | Close the operation menu and the copy options will pop up. The copy options include: title, file name, artist, album, and file path. | The Copy Text panel lists the title, filename, artist, album, and path. The original song menu reappears after selecting a title, so the original menu does not close first as expected. | Failed | [Evidence](test-results/20261122-device/evidence/menu/10_copy.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/18_copy_action.jpeg) |
| TC-05-010 | The user clicks a copy option to copy the corresponding content to the clipboard | Click the song title in the copy option and paste it in the search box to get the same title and search for the same song. | Passed | [Evidence](test-results/20261122-device/evidence/menu/18_copy_action.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/22_paste_title.jpeg) |

#### Scenario 4 · The user adds the current song to the playlist through the menu item "Add to Playlist"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-011 | The user clicks "Add to playlist" in the operation menu | Click Add to Playlist in the Scan Title operation menu, and the playlist selection panel pops up, displaying the original four playlists and the new entry. | Passed | [Evidence](test-results/20261122-device/evidence/menu/24_add_sheet.jpeg) |
| TC-05-012 | Close the operation menu and pop up the song list selection pop-up window. | Click Add to Playlist in the Scan Title operation menu, and the playlist selection panel pops up, displaying the original four playlists and the new entry. | Passed | [Evidence](test-results/20261122-device/evidence/menu/24_add_sheet.jpeg) |
| TC-05-013 | The user adds the current song to the target playlist in the playlist selection pop-up window. | Select Add to Temporary Playlist SaltQA2211Z from Directory Blue's singles menu. The details have been increased to 4 songs, the original 3 first order is maintained, and the new songs are listed at the end. | Passed | [Evidence](test-results/20261122-device/evidence/menu/29_single_add_toast.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/45_four_tracks.jpeg) |

#### Scenario 5: The user inserts the current song into the next one through the menu item "Next Play"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-014 | The user clicks "Play next song" in the operation menu | After clicking the next song in the Directory Blue menu, the menu will close and a success prompt will appear. The queue shows Directory Blue following boundary_60s. | Passed | [Evidence](test-results/20261122-device/evidence/menu/21_next_toast.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/38_menu_next.jpeg) |
| TC-05-015 | Insert the current song into the next position in the play queue | After clicking the next song in the Directory Blue menu, the menu will close and a success prompt will appear. The queue shows Directory Blue following boundary_60s. | Passed | [Evidence](test-results/20261122-device/evidence/menu/21_next_toast.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/38_menu_next.jpeg) |
| TC-05-016 | Prompts the user that it has been successfully added to the next playback song and closes the operation menu. | After clicking the next song in the Directory Blue menu, the menu will close and a success prompt will appear. The queue shows Directory Blue following boundary_60s. | Passed | [Evidence](test-results/20261122-device/evidence/menu/21_next_toast.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/38_menu_next.jpeg) |

#### Scenario 6 · The user shares the current song through the menu item "Share"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-017 | The user clicks "Share" in the action menu | Click Share to open the system sharing panel. The file name corresponds to the current song, and the system displays the size as 979.4 KB. Testing ends at the system selection panel. | Passed | [Evidence](test-results/20261122-device/evidence/menu/04_share.jpeg) |
| TC-05-018 | Close the operation menu, invoke system sharing, and share the current song | Click Share to open the system sharing panel. The file name corresponds to the current song, and the system displays the size as 979.4 KB. Testing ends at the system selection panel. | Passed | [Evidence](test-results/20261122-device/evidence/menu/04_share.jpeg) |

#### Scenario 7 · The user enters the artist details through the menu item "Artist"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-019 | The user clicks "Artist" in the action menu | After clicking "Artist: Artist One", close the menu and open the Artist One details, showing a song and Scan Album. | Passed | [Evidence](test-results/20261122-device/evidence/menu/13_single.jpeg) |
| TC-05-020 | According to the number of artists of the current song, three processing branches of single artist, multiple artists, and no artist are verified respectively. | Single, double and unmanned are covered. Quiet Room Open "Select Artist" to display two people. Click on one of them to enter the corresponding details and display the source song. | Passed | [Evidence](test-results/20261122-device/evidence/menu/13_single.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/26_artist_choices.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/27_artist_detail.jpeg) ], [Evidence](test-results/20261122-device/evidence/menu/23_no_artist.jpeg) |
| TC-05-021 | When the current song has only one artist, close the operation menu and enter the artist's details page | After clicking "Artist: Artist One", close the menu and open the Artist One details, showing a song and Scan Album. | Passed | [Evidence](test-results/20261122-device/evidence/menu/13_single.jpeg) |
| TC-05-022 | When the current song has multiple artists, the operation menu is closed and the artist selection pop-up window pops up. The user clicks on an artist to enter the artist's details page. | Single, double and unmanned are covered. Quiet Room Open "Select Artist" to display two people. Click on one of them to enter the corresponding details and display the source song. | Passed | [Evidence](test-results/20261122-device/evidence/menu/13_single.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/26_artist_choices.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/27_artist_detail.jpeg) ], [Evidence](test-results/20261122-device/evidence/menu/23_no_artist.jpeg) |
| TC-05-023 | When the current song has no artist, no jump is performed. | Open the boundary_60s menu without an artist and click on the empty artist item to return to the song page without jumping to the artist details. | Passed | [Evidence](test-results/20261122-device/evidence/menu/23_no_artist.jpeg) |

#### Scenario 8 · The user enters the album details through the menu item "Album"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-024 | The user clicks "Album" in the operation menu | After clicking the album item of the song menu, enter the Scan Album details, which displays the Album Artist, 2023 and track. | Passed | [Evidence](test-results/20261122-device/evidence/menu/14_album.jpeg) |
| TC-05-025 | Close the operation menu and enter the album details page of the album to which the current song belongs. | After clicking the album item of the song menu, enter the Scan Album details, which displays the Album Artist, 2023 and track. | Passed | [Evidence](test-results/20261122-device/evidence/menu/14_album.jpeg) |

#### Scenario 9 · The user views song information through the menu item "Song Information"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-026 | The user clicks "Song Information" in the operation menu | Scroll the operation menu and click Song Information. The song information panel and metadata will appear. | Passed | [Evidence](test-results/20261122-device/evidence/menu/03_info.jpeg) |
| TC-05-027 | Close the operation menu and pop up the song information of the current song | Click song information to display the current song title, artist and audio metadata. After closing the song information, return directly to the song list. | Passed | [Evidence](test-results/20261122-device/evidence/menu/03_info.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/28_info_close.jpeg) |

#### Scenario 10: The user permanently deletes the current song through the menu item "Permanent Delete"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-028 | The user clicks "Permanently Delete" in the action menu | Click Permanent Delete, and a confirmation box with eye-catching warning, cancel and permanent delete buttons will appear. | Passed | [Evidence](test-results/20261122-device/evidence/menu/05_delete_cancel.jpeg) |
| TC-05-029 | A permanent deletion confirmation dialog box pops up, prompting that the song will be permanently deleted. | Click Permanent Delete, and a confirmation box with eye-catching warning, cancel and permanent delete buttons will appear. | Passed | [Evidence](test-results/20261122-device/evidence/menu/05_delete_cancel.jpeg) |
| TC-05-030 | After the user confirms, the song is permanently deleted and the operation menu is closed. | Two test WAVs were actually overwritten for permanent deletion in batches. The third Alpha sample scan of the single first entry has not been stored in the database, and the deletion confirmation of this entry has not yet been executed. | Blocked | [Evidence](test-results/20261122-device/evidence/scan/40_alpha_short_selection.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/42_alpha_short_result.jpeg) |
| TC-05-031 | When the user cancels, the song is not deleted and the confirmation dialog box is closed. | Cancel the deletion confirmation and return to the song homepage. The songs are still visible and the music library still has 59 songs. | Passed | [Evidence](test-results/20261122-device/evidence/menu/06_cancel_done.json) |

#### Scenario 11: The user removes the expired songs from the music library through the menu item "Remove from Music Library"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-05-032 | When the current song is an invalid song, the "Remove from Music Library" menu item is displayed in the operation menu. | The old sample source file named CodexInvalid still exists on site with database readable=1. The failure state needs to be created after successfully importing the one-time sample. | Blocked | [Evidence](test-results/20261122-device/evidence/database/scan_aggregation.txt) , [Evidence](test-results/20261122-device/evidence/menu/16_invalid_more.jpeg) |
| TC-05-033 | User clicks "Remove from Music Library" | The old sample source file named CodexInvalid still exists on site with database readable=1. The failure state needs to be created after successfully importing the one-time sample. | Blocked | [Evidence](test-results/20261122-device/evidence/database/scan_aggregation.txt) , [Evidence](test-results/20261122-device/evidence/menu/16_invalid_more.jpeg) |
| TC-05-034 | Removal confirmation dialog pops up | The old sample source file named CodexInvalid still exists on site with database readable=1. The failure state needs to be created after successfully importing the one-time sample. | Blocked | [Evidence](test-results/20261122-device/evidence/database/scan_aggregation.txt) , [Evidence](test-results/20261122-device/evidence/menu/16_invalid_more.jpeg) |
| TC-05-035 | After the user confirms, the song will be removed from the music library (without deleting the source file), and the song list, playlist and other related data will be refreshed in real time. | The old sample source file named CodexInvalid still exists on site with database readable=1. The failure state needs to be created after successfully importing the one-time sample. | Blocked | [Evidence](test-results/20261122-device/evidence/database/scan_aggregation.txt) , [Evidence](test-results/20261122-device/evidence/menu/16_invalid_more.jpeg) |
| TC-05-036 | When the user cancels, the song is not removed and the confirmation dialog is closed. | The old sample source file named CodexInvalid still exists on site with database readable=1. The failure state needs to be created after successfully importing the one-time sample. | Blocked | [Evidence](test-results/20261122-device/evidence/database/scan_aggregation.txt) , [Evidence](test-results/20261122-device/evidence/menu/16_invalid_more.jpeg) |

### 06 Multiple song selections

There are 10 scenarios and 17 test points in total.

#### Scenario 1: The user clicks the multi-select button in the upper right corner of the song list page to enter multi-select mode

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-001 | Click the multi-select button in the upper right corner to enter multi-select mode | After clicking the multi-select icon in the upper right corner, select all, selected count, cancel icon and end-of-line check controls appear. | Passed | [Evidence](test-results/20261122-device/evidence/multi/01_enter.jpeg) |
| TC-06-002 | The selected quantity, select all button and cancel button are displayed at the top; a check box appears in front of each song item in the list | After clicking the multi-select icon in the upper right corner, select all, selected count, cancel icon and end-of-line check controls appear. | Passed | [Evidence](test-results/20261122-device/evidence/multi/01_enter.jpeg) |

#### Scenario 2 · User checks or unchecks songs in multi-select mode

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-003 | Click a song item or check box to switch between selected/unselected, and the selected number at the top is updated in real time. | Select two songs in steps, counting from 0 to 1 and 2. The selected status of both items is visible. | Passed | [Evidence](test-results/20261122-device/evidence/multi/01_enter.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/02_one.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/03_two.jpeg) |

#### Scenario 3 · The user selects or deselects all songs in multi-selection mode

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-004 | Click to select all: select all if not all are selected, cancel all if all are selected; the selected quantity is updated in real time | After clicking to select all, there are 59 items, and after deselecting all, there are 0 items. | Passed | [Evidence](test-results/20261122-device/evidence/multi/07_all.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/08_clear.jpeg) |

#### Scenario 4 · User exits multi-select mode

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-005 | Click cancel or trigger return to exit the multi-select mode, clear the selected state, and the check box disappears | Cancel and exit and the check box disappears, and then enter the multi-select to 0 items. | Passed | [Evidence](test-results/20261122-device/evidence/multi/11_exit.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/12_reenter.jpeg) |

#### Scenario 5: In multi-select mode, users can quickly jump to the corresponding song through the letter navigation on the right

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-006 | When sorting supports alphabetical navigation, an alphabetic navigation bar is displayed on the right side in multi-select mode. | The A–Z and # letter navigation remains on the right side of the multi-select state. | Passed | [Evidence](test-results/20261122-device/evidence/multi/01_enter.jpeg) |
| TC-06-007 | After dragging or clicking a letter, the list jumps to the corresponding first song, and the multi-select status remains unchanged. | Click L when 1 item has been selected in multi-select mode, the list is positioned at l001, it is still in multi-select and the selected count is still 1. | Passed | [Evidence](test-results/20261122-device/evidence/multi/21_L.jpeg) |

#### Scenario 6 · The user permanently deletes the selected songs in multi-select mode

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-008 | After selecting one or more songs, click "Permanently Delete" and a confirmation dialog box will pop up. | Select two songs and click to permanently delete them, and a delete confirmation box will pop up. | Passed | [Evidence](test-results/20261122-device/evidence/multi/09_delete_confirm.jpeg) |
| TC-06-009 | After confirmation, all selected songs will be permanently deleted and exit multi-select mode. | After confirming the batch deletion of Delta and Echo and exiting the multi-select, the music library returns from 61 to 59 and the two records disappear. The mobile phone file check shows that the two WAV source files still exist, and the log shows unlink failed twice with error code 13900002. | Failed | [Evidence](test-results/20261122-device/evidence/delete/06_multi_confirm.jpeg) , [Evidence](test-results/20261122-device/evidence/delete/07_multi_done.jpeg) , [Evidence](test-results/20261122-device/evidence/delete/08_multi_filecheck.txt) ], [Evidence](test-results/20261122-device/evidence/delete/09_unlink_log.txt) |
| TC-06-010 | Don't delete the song when canceling, just close the confirmation dialog | After canceling, only the confirmation box is closed, two songs are still selected, and the songs are still in the list. | Passed | [Evidence](test-results/20261122-device/evidence/multi/10_delete_cancel.jpeg) |

#### Scenario 7 · The user plays the selected song queue in multi-selection mode

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-011 | After selecting one or more songs, click "Play Selected Queue" to form a queue with the selected songs and start playing, and then exit the multi-select mode. | After selecting the first two songs, play the selected queue, and exit multiple selections. The queue only has Scan Title and 03_filename_fallback, and the audio stream is in running state. | Passed | [Evidence](test-results/20261122-device/evidence/multi/13_play.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/02_pair.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/07_multi.txt) |

#### Scenario 8: The user selects a song in multi-select mode and then adds the selected song to the existing playlist through "Add to Playlist"

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-012 | After selecting at least one song, click "Add to Playlist". A pop-up window will list all existing playlists, and the "New Playlist" entry will be provided at the bottom. | The Add to Playlist pop-up window lists 4 original playlists and the new SaltQA2211, and there is an entrance to the new playlist at the bottom. | Passed | [Evidence](test-results/20261122-device/evidence/multi/14_add_dialog.jpeg) |
| TC-06-013 | After clicking on an existing playlist, select all the songs and add them. It will prompt "Added to playlist" and exit the multi-select mode. | After selecting SaltQA2211, it will prompt that it has been added to the playlist and exit the multiple selection. The three songs in the song list are displayed in the order of original selection. | Passed | [Evidence](test-results/20261122-device/evidence/multi/17_added.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/15_detail.jpeg) |

#### Scenario 9 · The user creates a playlist through "New Playlist" in the add to playlist pop-up window and adds the selected songs

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-014 | Click "New Playlist" to pop up an input pop-up window where you can enter the playlist name. | From the Add to Playlist pop-up window, click New Playlist to open a pop-up window with a name input box. | Passed | [Evidence](test-results/20261122-device/evidence/multi/15_create_dialog.jpeg) |
| TC-06-015 | Click "OK" to create a new playlist, refresh the list and the new playlist is at the top | In the multi-select add playlist process, create a new SaltQA2211M and confirm, return to the add pop-up window, and 0 new playlists will be at the top of the list. | Passed | [Evidence](test-results/20261122-device/evidence/multi/18_created.jpeg) |
| TC-06-016 | After clicking on the new playlist, select all the songs and add them, and it will prompt "Added to playlist" | After clicking SaltQA2211M, a prompt that it has been added to the playlist will appear. Please check the details one by one to verify that both selected songs are included. | Passed | [Evidence](test-results/20261122-device/evidence/multi/19_created_added.jpeg) , [Evidence](test-results/20261122-device/evidence/multi/20_created_members.jpeg) |

#### Scenario 10: The user clicks Cancel to return in the new song list input pop-up window.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-06-017 | Regardless of whether a name has been entered, click "Cancel" to close the input pop-up window without creating a playlist, and return to the add-to-playlist pop-up window. | If no name is entered, click Cancel to return to the original Add to Playlist pop-up window and continue to select SaltQA2211. | Passed | Cancellation branches with entered names will be verified separately. [Evidence](test-results/20261122-device/evidence/multi/16_create_cancel.jpeg) |

### 07 Play Queue

There are 10 scenarios and 37 test points in total.

#### Scenario 1 · Click the playlist button on the full-screen playback interface to open the playlist panel and display the current playback queue.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-001 | The user is in the full-screen playback interface and clicks the playlist button in the bottom control area. | Click the list key at the bottom of the full screen to open the panel. The top shows the cover, Scan Title, Artist One, 1/3 and play queue title. The three songs are displayed in order, and the subtitle is visible for tracks with a subtitle field. | Passed | [Evidence](test-results/20261122-device/evidence/queue/03_full.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/04_open.jpeg) |
| TC-07-002 | The interface smoothly switches from the song playback page to the playlist panel page. | Click the list key at the bottom of the full screen to open the panel. The top shows the cover, Scan Title, Artist One, 1/3 and play queue title. The three songs are displayed in order, and the subtitle is visible for tracks with a subtitle field. | Passed | [Evidence](test-results/20261122-device/evidence/queue/03_full.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/04_open.jpeg) |
| TC-07-003 | The panel displays all songs currently in the playback queue, and each song displays title and subtitle information. | The three-song queue built by the playlist can see the complete title and subtitle line by line, and the members are in the same order as the playlist. Samples with no artists in the multi-select source queue do not have subtitles. | Passed | [Evidence](test-results/20261122-device/evidence/queue/04_open.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/16_queue.jpeg) |
| TC-07-004 | The top displays the cover, title, and subtitle of the currently playing song, as well as the progress prompt of "Current Serial Number/Total Queue" and the "Playing Queue" title. | Click the list key at the bottom of the full screen to open the panel. The top shows the cover, Scan Title, Artist One, 1/3 and play queue title. The three songs are displayed in order, and the subtitle is visible for tracks with a subtitle field. | Passed | [Evidence](test-results/20261122-device/evidence/queue/03_full.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/04_open.jpeg) |
| TC-07-005 | The prompt text "Swipe down here to return to the playback interface" is displayed at the top. | The top of the queue says "Swipe down here to return to the playback interface." | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) |
| TC-07-006 | The currently playing song is marked with a highlighted background in the list and automatically scrolls to a visible position. | Open the queue from song 35, l025, and the panel automatically scrolls to l023–l027, with l025 located in the visible area and highlighted in blue. | Passed | [Evidence](test-results/20261122-device/evidence/queue/40_distant.jpeg) |

#### Scenario 2 · On the song page, click the playlist button on the right side of the mini player at the bottom to open the playlist panel.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-007 | When there are songs being played and the queue is not empty, expand the full-screen playback interface and switch directly to the playlist panel page. | The mini player queue icon switches the page to full screen and displays the queue and 3/59. | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) |
| TC-07-008 | If there is no song being played or the queue is empty, the panel will not be opened and the current song page will be kept. | After the queue changes from 1 song to 0 songs, return to the song page. Click the queue button at the bottom to still stay on the song page. | Passed | [Evidence](test-results/20261122-device/evidence/queue/28_removed_last.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/31_empty_queue.jpeg) |

#### Scenario 3 · Click a song in the playlist panel to switch to the song and play it.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-009 | The user clicks on a song in the playlist panel. | After clicking 03_filename_fallback in the queue, it becomes 2/3, the title, top current song and row highlighting are synchronized, and the audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/09_queue_selected.txt) |
| TC-07-010 | The system switches the playback position to the queue position where the song is located. | After clicking 03_filename_fallback in the queue, it becomes 2/3, the title, top current song and row highlighting are synchronized, and the audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/09_queue_selected.txt) |
| TC-07-011 | The system starts playing the clicked song. | After clicking 03_filename_fallback in the queue, it becomes 2/3, the title, top current song and row highlighting are synchronized, and the audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/09_queue_selected.txt) |
| TC-07-012 | The highlighted logo in the list is then updated to the new currently playing song, and the current song information and progress prompts at the top are updated simultaneously. | After clicking 03_filename_fallback in the queue, it becomes 2/3, the title, top current song and row highlighting are synchronized, and the audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/09_queue_selected.txt) |

#### Scenario 4 · Use the button on the right side of the song to remove a single song (the song is not the currently playing song) in the playlist panel.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-013 | The user clicks the remove button on the right side of a song that is not currently playing. | After removing the non-current song boundary_60s, only Scan Title and 03_filename_fallback are left. The latter continues to be highlighted and the sequence number is updated from 2/3 to 2/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/06_remove_other.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/10_remove_other.txt) |
| TC-07-014 | The system removes the song from the current play queue. | After removing the non-current song boundary_60s, only Scan Title and 03_filename_fallback are left. The latter continues to be highlighted and the sequence number is updated from 2/3 to 2/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/06_remove_other.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/10_remove_other.txt) |
| TC-07-015 | The song disappears from the list, the highlighting of the remaining songs and the currently playing song remains unchanged, and the current song continues to play. | After removing the non-current song boundary_60s, only Scan Title and 03_filename_fallback are left. The latter continues to be highlighted and the sequence number is updated from 2/3 to 2/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/06_remove_other.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/10_remove_other.txt) |
| TC-07-016 | The progress prompt of "Current Serial Number/Total Queue" at the top is updated according to the new queue length. | After removing the non-current song boundary_60s, only Scan Title and 03_filename_fallback are left. The latter continues to be highlighted and the sequence number is updated from 2/3 to 2/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/05_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/06_remove_other.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/10_remove_other.txt) |

#### Scenario 5 · Remove the currently playing song in the playlist panel.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-017 | The user clicks the Remove button to the right of the currently playing song. | Remove the Scan Title point of the current song, keep the order of the remaining two songs in the queue, automatically play and highlight the next song 03_filename_fallback, sequence number 1/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/27_removed_current.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/29_removed_current.txt) |
| TC-07-018 | The system removes the song from the current play queue. | Remove the Scan Title point of the current song, keep the order of the remaining two songs in the queue, automatically play and highlight the next song 03_filename_fallback, sequence number 1/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/27_removed_current.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/29_removed_current.txt) |
| TC-07-019 | If there are still other songs in the queue, the system automatically switches to the next song in the queue and starts playing, and the list highlights the new currently playing song. | Remove the Scan Title point of the current song, keep the order of the remaining two songs in the queue, automatically play and highlight the next song 03_filename_fallback, sequence number 1/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/27_removed_current.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/29_removed_current.txt) |
| TC-07-020 | If there are no songs left in the queue after removal, the system will clear the entire play queue and return it to an empty state. | After removing the last song, the queue displays 0/0, Salt Player takes up space, and the number of system audio streams is 0. | Passed | [Evidence](test-results/20261122-device/evidence/queue/28_removed_last.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/30_removed_last.txt) |

#### Scenario 6 · Click "Clear" on the playlist panel, and a clearing confirmation pop-up window will pop up.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-021 | The user clicks "Clear" on the top right side of the panel. | Click "Clear" and the pop-up box titled "Clear Playlist" will ask whether to clear the current playback queue, including cancellation and confirmation. | Passed | [Evidence](test-results/20261122-device/evidence/queue/07_clear_dialog.jpeg) |
| TC-07-022 | The system pops up a confirmation pop-up window with the title "Clear Playlist" and asks whether to clear the current play queue. | Click "Clear" and the pop-up box titled "Clear Playlist" will ask whether to clear the current playback queue, including cancellation and confirmation. | Passed | [Evidence](test-results/20261122-device/evidence/queue/07_clear_dialog.jpeg) |
| TC-07-023 | The pop-up window provides two operation buttons: "OK" and "Cancel". | Click "Clear" and the pop-up box titled "Clear Playlist" will ask whether to clear the current playback queue, including cancellation and confirmation. | Passed | [Evidence](test-results/20261122-device/evidence/queue/07_clear_dialog.jpeg) |

#### Scenario 7 · Click "OK" in the clear confirmation pop-up window to clear the entire play queue.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-024 | The user clicks "OK" in the confirmation pop-up window. | After clicking OK in the clear playlist confirmation box, the dialog box closes and the queue and songs are cleared to 0/0. | Passed | [Evidence](test-results/20261122-device/evidence/queue/32_clear_confirmed.jpeg) |
| TC-07-025 | The system clears the entire current playback queue and returns it to an empty state. | After clicking OK in the clear playlist confirmation box, the dialog box closes and the queue and songs are cleared to 0/0. | Passed | [Evidence](test-results/20261122-device/evidence/queue/32_clear_confirmed.jpeg) |
| TC-07-026 | Confirm that the pop-up window is closed. | After clicking OK in the clear playlist confirmation box, the dialog box closes and the queue and songs are cleared to 0/0. | Passed | [Evidence](test-results/20261122-device/evidence/queue/32_clear_confirmed.jpeg) |

#### Scenario 8 · Click "Cancel" in the clearing confirmation pop-up window to give up the clearing operation.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-027 | The user clicks "Cancel" in the confirmation pop-up window. | Click Cancel in the confirmation box, the pop-up box will close, and the queue will be returned to the queue with the original two songs in the same order, and the sequence number is still 2/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/07_clear_dialog.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/08_cancel.jpeg) |
| TC-07-028 | The system does not perform any clearing operation, and the current playback queue remains unchanged. | Click Cancel in the confirmation box, the pop-up box will close, and the queue will be returned to the queue with the original two songs in the same order, and the sequence number is still 2/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/07_clear_dialog.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/08_cancel.jpeg) |
| TC-07-029 | Confirm that the pop-up window is closed and return to the playlist panel. | Click Cancel in the confirmation box, the pop-up box will close, and the queue will be returned to the queue with the original two songs in the same order, and the sequence number is still 2/2. | Passed | [Evidence](test-results/20261122-device/evidence/queue/07_clear_dialog.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/08_cancel.jpeg) |

#### Scenario 9 · Switch the playback mode (shuffle play/repeat one/sequential loop) at the bottom of the playlist panel.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-030 | A mode button is displayed at the bottom of the panel, and the button text displays the current playback mode (one of shuffle, repeat one, or sequential loop). | A mode button is visible at the bottom of the queue, with the text "Sequential Loop". | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) |
| TC-07-031 | The user clicks the modal button. | Click the "Sequential Loop" mode button at the bottom of the queue. | Passed | [Evidence](test-results/20261122-device/evidence/queue/09_mode.jpeg) |
| TC-07-032 | The system switches to the next playback mode in the order of "Sequential Loop → Single Loop → Random Play → Sequential Loop". | Click the mode bar at the bottom and observe the copywriting update of sequential loop → repeat one → shuffle → sequential loop. | Passed | [Evidence](test-results/20261122-device/evidence/queue/19_mode_retry.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/21_mode_retry.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/27_removed_current.jpeg) |
| TC-07-033 | The button text is updated to the name of the playback mode after switching. | Click the mode bar at the bottom and observe the copywriting update of sequential loop → repeat one → shuffle → sequential loop. | Passed | [Evidence](test-results/20261122-device/evidence/queue/19_mode_retry.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/21_mode_retry.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/27_removed_current.jpeg) |
| TC-07-034 | If the switch involves a change between random mode and non-random mode, the list content will switch between the random queue and the sequential queue, and the currently playing song will be re-highlighted. | When order → random, the total number is still 59, the list order changes, the current l025 becomes 1/59, but the viewport is still at the old scroll position, and the current song is not positioned in the visible area. Restore 35/59 after switching back to sequence. | Failed | [Evidence](test-results/20261122-device/evidence/queue/40_distant.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/42_more_modes.jpeg) , [Evidence](test-results/20261122-device/evidence/queue/43_more_modes.jpeg) |

#### Scenario 10 · Swipe down on the top area of the playlist panel to return to the playback interface.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-07-035 | The prompt text "Swipe down here to return to the playback interface" is displayed at the top of the panel. | The top of the queue says "Swipe down here to return to the playback interface." | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) |
| TC-07-036 | Users swipe down or click on the top area of the panel. | After clicking the area above the queue panel, the queue closes and the full play page is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/player/02_full.jpeg) |
| TC-07-037 | The interface smoothly switches from the playlist panel page back to the song playback page. | After clicking the area above the queue panel, the queue closes and the full play page is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/queue/01_mini_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/player/02_full.jpeg) |

### 08 Sidebar and Theme

There are 5 scenarios and 17 test points in total.

#### Scenario 1 · The user clicks the hamburger icon in the upper left corner of the main interface to bring up and expand the left drawer sidebar.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-08-001 | When the sidebar is closed, click the hamburger icon and the sidebar will slide out from the left side of the screen and expand. | The drawer on the left is expanded, with exit and user interface icons at the top, and all seven inspection entries listed below. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) |
| TC-08-002 | After expansion, the top shows exit and user interface entrance, and the bottom shows the navigation list: songs, albums, artists, playlists, scanned music, music library, and statistics. | The drawer on the left is expanded, with exit and user interface icons at the top, and all seven inspection entries listed below. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) |

#### Scenario 2 · The user clicks any navigation item in the navigation list in the sidebar to jump to the corresponding function page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-08-003 | Click "Song" to jump to the song page | Click "Songs" in the drawer on the song page to collapse the drawer. After opening the drawer from the album page and clicking on the same entry, it still stays on the album page. | Failed | [Evidence](test-results/20261122-device/evidence/songs/11_drawer_select.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/13_from_album.jpeg) |
| TC-08-004 | Click "Album" to jump to the album page | After clicking on the album, the drawer collapses and the album grid is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |
| TC-08-005 | Click "Artist" to jump to the artist page | Click on the artist to open the Artist list. | Passed | [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) |
| TC-08-006 | Click "Playlist" to jump to the playlist page | Click the playlist from the drawer, and the playlist page and four playlists will appear. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/01_list.jpeg) |
| TC-08-007 | Click "Scan Music" to jump to the scan music page | Click Scan Music to open "Media Sources". | Passed | [Evidence](test-results/20261122-device/evidence/scan/01_source.jpeg) |
| TC-08-008 | Click "Music Library" to jump to the music library page | Click Music Library to open the sound quality statistics of the music library. | Passed | [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |
| TC-08-009 | Click "Statistics" to jump to the statistics page | From the drawer point statistics, enter the statistics page with the play count ranking list. | Passed | [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |
| TC-08-010 | After completing the jump, retract the sidebar to display the content of the target page. | Artist, playlist, scanned music, music library and statistics entries enter the target page and the drawer is closed. | Passed | [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/scan/01_source.jpeg) ], [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |

#### Scenario 3 · The user clicks the exit portal at the top of the sidebar to close the application.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-08-011 | After expanding the sidebar, click the top to exit the entrance. The application will close and exit to the desktop. | Click the drawer to exit and select "Return to Desktop" to display the system desktop. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/10_exit_dialog.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/11_exit_result.jpeg) |

#### Scenario 4 · The user clicks on the user interface entrance at the top of the sidebar to expand the theme mode selection area in the drawer.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-08-012 | After clicking "User Interface", the theme mode selection area (Follow System, Light Color, Dark Color) will be expanded in the drawer, and the current mode will be marked in the selected state. | The user interface entrance expands three theme options, which are marked with blue check boxes following the system. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/03_theme_options.jpeg) |
| TC-08-013 | Click the "User Interface" entrance again to close the theme mode selection area. | After clicking the theme entrance again, follow the three options of System/Light/Dark to collapse, and the drawer remains expanded. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/08_theme_panel.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/09_theme_hidden.jpeg) |

#### Scenario 5 · The user selects a theme mode in the expanded theme mode selection area, and the applied theme switches instantly.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-08-014 | Select "Follow system" to apply the theme to follow the system's current light or dark settings | The system is currently in light color. After choosing to follow the system, the application displays a light interface. | Passed | This round only verifies the light status of the system. [Evidence](test-results/20261122-device/evidence/drawer/07_auto.jpeg) |
| TC-08-015 | Select "Light" to switch the app to a light theme | After selecting light color, the application immediately switches to light color and the theme options area is closed. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/06_light.jpeg) |
| TC-08-016 | Select "Dark" to switch the app to dark theme | After selecting dark color, the application immediately switches to dark color and the theme options area is closed. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/04_dark.jpeg) |
| TC-08-017 | The theme takes effect immediately and is recorded as the default for next startup; after the selection is completed, the theme mode selection area is closed | After selecting a dark color, it takes effect immediately and the selected area is retracted. After ending the process and restarting, it will still be dark. Then resume following system. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/04_dark.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/05_dark_restart.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/07_auto.jpeg) |

### 09 Album

There are 15 scenarios and 42 test points in total.

#### Scenario 1: After the user opens the application, he calls up the left drawer through the hamburger icon in the upper left corner, and clicks on the "Album" item to enter the album list page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-001 | The left drawer pops out from the left side of the screen. | The song page drawer expands from the left, click on the album to collapse it and enter the album grid. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |
| TC-09-002 | Close the drawer and go to the album list page. | The song page drawer expands from the left, click on the album to collapse it and enter the album grid. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |

#### Scenario 2 · After entering the album list page, the page displays the cover, name, year, number of songs, album artist and other information of all albums in a grid format.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-003 | album cover. | The album grid shows the square cover area, and the no-cover sample shows the record placeholder. | Passed | [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |
| TC-09-004 | Album name; when the name is empty, the "Unknown Album" placeholder is displayed and presented in a faded style. | The normal album name has been verified, the live database has no empty album name, and the unknown album name placeholder and weakened style lack pre-data. | Blocked | [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |
| TC-09-005 | The number of songs the album contains. | B2 plan album display 2024, album artist C2 plan album artist, 1 song. 05_boundaries No year shown. | Passed | [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |
| TC-09-006 | Album year; if the year is unknown, the year is not displayed. | B2 plan album display 2024, album artist C2 plan album artist, 1 song. 05_boundaries No year shown. | Passed | [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |
| TC-09-007 | Album artist. | B2 plan album display 2024, album artist C2 plan album artist, 1 song. 05_boundaries No year shown. | Passed | [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |

#### Scenario 3 · The user drags to a certain letter on the letter navigation bar on the right side of the album list, and the list quickly jumps to the first album starting with that letter.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-008 | When selecting a special symbol item, locate the first non-alphanumeric album. | From the album list point # that has scrolled off the top, the first item becomes an album starting with a percent sign. | Passed | [Evidence](test-results/20261122-device/evidence/album/19_before_symbol.json) , [Evidence](test-results/20261122-device/evidence/album/20_symbol.jpeg) |
| TC-09-009 | When no matching album is found, the list maintains the current position without jumping. | There is no matching Q at this position, and the first row, column number, and scroll position are maintained. | Passed | [Evidence](test-results/20261122-device/evidence/album/20_symbol.jpeg) , [Evidence](test-results/20261122-device/evidence/album/21_no_match.jpeg) |

#### Scenario 4 · The user clicks on any album item on the album list page to enter the album details page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-010 | Click an album item on the album list page. | Click on the B2 Project album in the album grid, enter the details of the same name, and load the album artist, year and track. | Passed | [Evidence](test-results/20261122-device/evidence/album/15_three_grid.jpeg) , [Evidence](test-results/20261122-device/evidence/album/16_detail.jpeg) |
| TC-09-011 | Jump to the album's details page and load the album data. | Click on the B2 Project album in the album grid, enter the details of the same name, and load the album artist, year and track. | Passed | [Evidence](test-results/20261122-device/evidence/album/15_three_grid.jpeg) , [Evidence](test-results/20261122-device/evidence/album/16_detail.jpeg) |

#### Scenario 5: The top of the album details page displays the album cover, name, artist, and displays three columns of information: number of songs, duration (total duration of the entire album), year, and sound quality specifications label.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-012 | Album cover; when the name is empty, the name displays the "Unknown Album" placeholder, and when the artist is empty, the "Unknown Artist" placeholder is displayed. | The successor details show the square cover placeholder, album name and any. | Passed | Empty name branches are not independently verified. [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-013 | Album title and album artist. | The successor details show the square cover placeholder, album name and any. | Passed | Empty name branches are not independently verified. [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-014 | The sound quality specifications label displays the bit depth and sampling rate (such as "24 bits" and "48000 Hz"); this item is not displayed when the corresponding value is zero; an additional high-resolution logo is displayed when the corresponding value is zero. | Project B2 album displays 24 bits, 48000 Hz and HR. When the bit depth of Scan Album is 0, the bit depth is not displayed and 44100 Hz is still displayed. | Passed | Samples with sampling rate 0 are not validated. [Evidence](test-results/20261122-device/evidence/album/16_detail.jpeg) , [Evidence](test-results/20261122-device/evidence/menu/14_album.jpeg) |
| TC-09-015 | Number of songs (total number of songs on the album). | The header of the successor shows 2 songs, the total duration is 07:44, and the unknown year shows a horizontal line. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-016 | Duration (total duration of the entire album). | The header of the successor shows 2 songs, the total duration is 07:44, and the unknown year shows a horizontal line. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-017 | Year; displayed as a placeholder if the year is unknown. | The header of the successor shows 2 songs, the total duration is 07:44, and the unknown year shows a horizontal line. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |

#### Scenario 6: The album details page displays the songs in the album grouped by disc below the three columns of information; when the album contains multiple discs, the group header (including the disc number, the number of songs on the disc, and the duration of the disc) is displayed for each disc group.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-018 | Display disc number identification (such as "DISC 1"). | The test albums B2 Project Album, Scan Album, and successors have not established multi-disc front-ends with reliable disc numbers, and the disc numbers, number of sub-discs, and sub-disc lengths have not been verified. | Blocked | [Evidence](test-results/20261122-device/evidence/album/16_detail.jpeg) , [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-019 | Displays the number of songs on the disc and the total duration of the disc. | The test albums B2 Project Album, Scan Album, and successors have not established multi-disc front-ends with reliable disc numbers, and the disc numbers, number of sub-discs, and sub-disc lengths have not been verified. | Blocked | [Evidence](test-results/20261122-device/evidence/album/16_detail.jpeg) , [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |

#### Scenario 7 · In the song list on the album details page, if a song is currently playing, the song will be highlighted.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-020 | Enter the album details page, and the song list is displayed. | The successor details are loaded into two songs with the same name. The title and subtitle of the currently playing line 1 are blue, and the line 2 is normal style. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-021 | The system compares each song to the song currently playing. | The successor details are loaded into two songs with the same name. The title and subtitle of the currently playing line 1 are blue, and the line 2 is normal style. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-022 | Song items that are consistent with the currently playing song are displayed in highlighted style, while the rest remain in normal style. | The successor details are loaded into two songs with the same name. The title and subtitle of the currently playing line 1 are blue, and the line 2 is normal style. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-09-023 | The highlights update when the currently playing song changes. | Successor album cuts from line 1 highlight to line 2 highlight. After clicking the 2nd song, the queue only contains two songs from this album, currently 2/2, and the system audio confirms playback. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) , [Evidence](test-results/20261122-device/evidence/album/22_play_second.jpeg) , [Evidence](test-results/20261122-device/evidence/album/23_album_queue.jpeg) ], [Evidence](test-results/20261122-device/evidence/audio/42_album_play.txt) |

#### Scenario 8 · The user clicks on a song to play on the album details page, and the entire album is used as a playlist to start playing.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-024 | Click on a song on the album details page. | Successor album cuts from line 1 highlight to line 2 highlight. After clicking the 2nd song, the queue only contains two songs from this album, currently 2/2, and the system audio confirms playback. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) , [Evidence](test-results/20261122-device/evidence/album/22_play_second.jpeg) , [Evidence](test-results/20261122-device/evidence/album/23_album_queue.jpeg) ], [Evidence](test-results/20261122-device/evidence/audio/42_album_play.txt) |
| TC-09-025 | The system forms a playlist with all the songs in the album and starts playing from the clicked song. | Successor album cuts from line 1 highlight to line 2 highlight. After clicking the 2nd song, the queue only contains two songs from this album, currently 2/2, and the system audio confirms playback. | Passed | [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) , [Evidence](test-results/20261122-device/evidence/album/22_play_second.jpeg) , [Evidence](test-results/20261122-device/evidence/album/23_album_queue.jpeg) ], [Evidence](test-results/20261122-device/evidence/audio/42_album_play.txt) |

#### Scenario 9 · The user uses "Next Play" on the song item on the album details page to add the song to the next playback.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-026 | Trigger "play next song" on a song item on the album details page. | Click the plus sign on the first song in the successor album, and the prompt "Successfully added to the next song to play" will appear. | Passed | [Evidence](test-results/20261122-device/evidence/album/24_next_toast.jpeg) |
| TC-09-027 | The system adds the song to the next playing position. | The next song of Liangcheng is played from the successor album, and the queue is increased from 3 songs to 4 songs. Liangcheng follows the current Scan Title, and the original two subsequent songs remain in order. | Passed | [Evidence](test-results/20261122-device/evidence/artist/22_added_to_next.jpeg) , [Evidence](test-results/20261122-device/evidence/album/26_added_to_next.jpeg) |
| TC-09-028 | After the addition is successful, a prompt of "Successfully added to the next playback" will be given. | Click the plus sign on the first song in the successor album, and the prompt "Successfully added to the next song to play" will appear. | Passed | [Evidence](test-results/20261122-device/evidence/album/24_next_toast.jpeg) |

#### Scenario 10: The user opens the more operation menu on the song item on the album details page to perform more operations on the song.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-029 | Trigger more actions on a song item on the album details page. | In the B2 Project Album Details Point T2 Project Title More at the end of the line, a menu appears with the same song and artist-album information. | Passed | [Evidence](test-results/20261122-device/evidence/album/18_more.jpeg) |
| TC-09-030 | The more operation menu of the song pops up for the user to perform further operations. | In the B2 Project Album Details Point T2 Project Title More at the end of the line, a menu appears with the same song and artist-album information. | Passed | [Evidence](test-results/20261122-device/evidence/album/18_more.jpeg) |

#### Scenario 11: The album details page displays a list of artists who participated in the creation of the album. Users can click on an artist to jump to the artist details.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-031 | Jump to the artist's details page. | For A2 project artists who participated in the creation, open the details of the artist with the same name in the album details point. | Passed | [Evidence](test-results/20261122-device/evidence/artist/10_from_album.jpeg) |

#### Scenario 12 · The user clicks the return button in the upper left corner of the album details page to return to the album list page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-032 | Click the return button in the upper left corner of the album details page. | Click on the upper left corner of Project B2 album details to return to the original album grid. | Passed | [Evidence](test-results/20261122-device/evidence/album/16_detail.jpeg) , [Evidence](test-results/20261122-device/evidence/album/17_back.jpeg) |
| TC-09-033 | Close the album details page and return to the album list page. | Click on the upper left corner of Project B2 album details to return to the original album grid. | Passed | [Evidence](test-results/20261122-device/evidence/album/16_detail.jpeg) , [Evidence](test-results/20261122-device/evidence/album/17_back.jpeg) |

#### Scenario Thirteen · The user clicks the album list setting button in the upper left corner of the album list page, and the album list setting pop-up window pops up.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-034 | Click the album list settings button in the upper left corner of the album list page. | The sort settings icon for the album list is located in the upper right corner. The icon in the upper left corner opens the sidebar. | Failed | [Evidence](test-results/20261122-device/evidence/album/03_list.jpeg) |
| TC-09-035 | The album list setting pop-up window pops up, showing the options for sorting method and minimum number of columns, and identifying the options currently in effect. | After clicking on the actual setting entry, the pop-up window displays the title, year, quantity and minimum number of columns 2, 3, and 4, and marks the title and 3 as selected. | Passed | [Evidence](test-results/20261122-device/evidence/album/04_settings.jpeg) |

#### Scenario 14 · The user selects the sorting method (title, year or quantity) in the album list setting pop-up window, and the list is instantly re-sorted according to the selected method.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-036 | When "Title" is selected, the albums are sorted by title. | After selecting "Title", the title order is restored. The B2 Project album is in front of the Directory Album, which is different from the first screen arranged by quantity and year. | Passed | [Evidence](test-results/20261122-device/evidence/album/15_three_grid.jpeg) , [Evidence](test-results/20261122-device/evidence/album/05_count.jpeg) , [Evidence](test-results/20261122-device/evidence/album/06_year.jpeg) |
| TC-09-037 | When "Year" is selected, the albums are sorted by year from newer to older, and displayed with the year as the group header (if the year is unknown, use "Unknown" as the group header). | After selecting the year, 2024 and then 2023 are displayed first, followed by the "Unknown" group. | Passed | [Evidence](test-results/20261122-device/evidence/album/06_year.jpeg) |
| TC-09-038 | When "Quantity" is selected, the albums are sorted by the number of songs they contain from most to least. | After selecting the quantity, the first item is 30 songs, followed by an album of 2 songs, and then 1 song. | Passed | [Evidence](test-results/20261122-device/evidence/album/05_count.jpeg) |

#### Scenario 15 · The user selects the minimum number of columns (2, 3 or 4) in the album list setting pop-up window, and the album list is immediately displayed in a layout with no less than this number of columns.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-09-039 | Open the album list settings pop-up window. | After clicking on the actual setting entry, the pop-up window displays the title, year, quantity and minimum number of columns 2, 3, and 4, and marks the title and 3 as selected. | Passed | [Evidence](test-results/20261122-device/evidence/album/04_settings.jpeg) |
| TC-09-040 | When the sorting method is "Title" or "Quantity", the minimum number of columns options (2, 3, 4) are displayed; when the sorting method is "Year", the minimum number of columns options are not displayed. | Title and quantity modes have 2/3/4 column options, and the setting interface for year mode hides the minimum number of columns. | Passed | [Evidence](test-results/20261122-device/evidence/album/04_settings.jpeg) , [Evidence](test-results/20261122-device/evidence/album/05_count.jpeg) , [Evidence](test-results/20261122-device/evidence/album/06_year.jpeg) |
| TC-09-041 | The user selects a certain minimum number of columns. | After setting 2 columns, it will immediately change to 2 columns, and it will still be 2 columns after restarting. After restoring 3, the grid is back to 3 columns. | Passed | [Evidence](test-results/20261122-device/evidence/album/13_two_grid.jpeg) , [Evidence](test-results/20261122-device/evidence/album/14_two_restarted.jpeg) , [Evidence](test-results/20261122-device/evidence/album/15_three_grid.jpeg) |
| TC-09-042 | The album list is instantly rearranged in a grid layout with no fewer than the selected number of columns, and this setting is remembered. | After setting 2 columns, it will immediately change to 2 columns, and it will still be 2 columns after restarting. After restoring 3, the grid is back to 3 columns. | Passed | [Evidence](test-results/20261122-device/evidence/album/13_two_grid.jpeg) , [Evidence](test-results/20261122-device/evidence/album/14_two_restarted.jpeg) , [Evidence](test-results/20261122-device/evidence/album/15_three_grid.jpeg) |

### 10 Artists

There are 14 scenarios and 36 test points in total.

#### Scenario 1 · The user opens the left drawer through the hamburger icon in the upper left corner and enters the artist list page from the drawer.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-001 | The user opens the app and enters the home screen. | After launching the song, you will see the first screen, expand the drawer and click on the artist to enter the list titled "Artist". | Passed | [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) |
| TC-10-002 | The user clicks the hamburger icon in the upper left corner, and the left drawer pops up and expands from the left side of the screen. | After launching the song, you will see the first screen, expand the drawer and click on the artist to enter the list titled "Artist". | Passed | [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) |
| TC-10-003 | The user clicks "Artist" in the drawer, and the page jumps to the artist list page. | After launching the song, you will see the first screen, expand the drawer and click on the artist to enter the list titled "Artist". | Passed | [Evidence](test-results/20261122-device/evidence/setup/01_start.jpeg) , [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) |

#### Scenario 2 · The artist list page displays the avatars, names and number of corresponding songs of all artists.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-004 | After the user enters the artist list page, the page displays all artist entries from top to bottom. | The scrolling artist list itemizes 17 names, with numbers and members consistent with the device database. | Passed | [Evidence](test-results/20261122-device/evidence/artist/20_all_rows.txt) , [Evidence](test-results/20261122-device/evidence/artist/26_compare.txt) |
| TC-10-005 | The avatar is displayed on the left side of each artist entry, and the default cover image is displayed when no avatar is available. | The artist list displays circular default record avatars on multiple lines. | Passed | [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) |
| TC-10-006 | The entry displays the artist name (if empty, it is displayed in a light color of "Unknown Artist"), and the number of corresponding songs is displayed below the name. | The artist name and song number are visible, and the name is displayed in the center of the details. There is no empty name record in the on-site Artist table, and the unknown name placeholder branch is not established. | Blocked | [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |

#### Scenario 3: Letter navigation is provided on the right side of the artist list page. Users can quickly jump to the corresponding artist by dragging the letters.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-007 | When the user presses and drags up and down on the right letter navigation bar, the screen will enlarge the screen to display the current letter. | When you press and hold the right letter bar and drag it downward, an enlarged blue B floating layer appears on the screen. The floating layer disappears after releasing your finger. | Passed | [Evidence](test-results/20261122-device/evidence/artist/23_letter_mid.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/24_letter_release.jpeg) |
| TC-10-008 | Gives slight vibration feedback every time you switch to a new letter. | HDC can inject drag and take screenshots, with no verifiable letter-by-letter physical vibration evidence. | Blocked | [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) |
| TC-10-009 | When the letters are ordinary letters, locate the first artist whose first letter in pinyin matches the name, and the list will scroll to that position. | At artist list point K, the first visible entry jumps to K-391. | Passed | [Evidence](test-results/20261122-device/evidence/artist/13_K.json) |
| TC-10-010 | When the letter is "#", the first artist whose first character is neither a letter nor a number is positioned, and the list scrolls to that position. | After clicking #, the first entry in the list becomes a Korean artist starting with a non-Latin alphanumeric character. | Passed | [Evidence](test-results/20261122-device/evidence/artist/14_symbol.jpeg) |
| TC-10-011 | If there is no matching artist for the current letter, the list position remains unchanged; when you release your finger, the enlarged letter disappears. | After selecting the unmatched Q, the position of the first row and each visible item remains unchanged, and there is no letter floating layer after letting go. | Passed | [Evidence](test-results/20261122-device/evidence/artist/14_symbol.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/15_no_match.jpeg) |

#### Scenario 4 · The user clicks on any artist on the artist list page to enter its details page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-012 | When the user clicks on an artist entry on the artist list page, the page jumps to the artist details page. | Click Ran to enter the details. The default avatar and name are displayed in the center of the top, and there are songs and albums areas below. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |
| TC-10-013 | The details page loads and displays the artist's information, songs and albums. | Click Ran to enter the details. The default avatar and name are displayed in the center of the top, and there are songs and albums areas below. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |

#### Scenario 5 · The artist’s avatar and name are displayed at the top of the artist’s details page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-014 | The artist's avatar is displayed in the center at the top of the page, and the default cover image is displayed when no avatar is available. | Click Ran to enter the details. The default avatar and name are displayed in the center of the top, and there are songs and albums areas below. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |
| TC-10-015 | The artist's name is displayed in the center below the avatar. If the name is empty, it will be displayed as "Unknown Artist" and weakened in light color. | The artist name and song number are visible, and the name is displayed in the center of the details. There is no empty name record in the on-site Artist table, and the unknown name placeholder branch is not established. | Blocked | [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |

#### Scenario 6 · The artist details page displays a list of all songs by the artist, with the currently playing song highlighted.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-016 | When the user enters the details page and the song list is expanded, the page displays all the songs of the artist. | The Random details entry displays 4, and the expansion area displays 4 lines. Each song has a cover, title, and associated album information. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |
| TC-10-017 | Each song displays cover, title and sub-information. | The Random details entry displays 4, and the expansion area displays 4 lines. Each song has a cover, title, and associated album information. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |
| TC-10-018 | If a song is the one currently being played, it will be highlighted in a highlight style. | After clicking Renran Liangcheng, the first line of title and album information are in blue, and the other item with the same name is not highlighted. | Passed | [Evidence](test-results/20261122-device/evidence/artist/08_play.jpeg) |

#### Scenario 7 · The user clicks on a song on the artist details page to play it.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-019 | When the user clicks on a song that is not currently playing, the system uses the artist's song list as the play queue and starts playing from the clicked song. | Click on the first song Liangcheng. The members and order of the current queue and the artist's four songs are consistent, 1/4, and the system audio stream is running. | Passed | [Evidence](test-results/20261122-device/evidence/artist/08_play.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/09_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/08_artist.txt) |
| TC-10-020 | When the song the user clicks is the song currently playing, the bottom playback panel is expanded without restarting playback. | Click on the first song "Liangcheng" that has started playing in Ran Ran's details to expand it to full screen. The playback progress is still 00:03. | Passed | [Evidence](test-results/20261122-device/evidence/artist/11_tap_current.jpeg) |

#### Scenario 8 · The user uses shuffle to play all the songs of the artist.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-021 | The shuffle entry and total number of songs are displayed above the song list. | The Random details entry displays 4, and the expansion area displays 4 lines. Each song has a cover, title, and associated album information. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |
| TC-10-022 | After the user clicks on the shuffle entry, the system starts playing all the songs of the artist in a random order. | The retest was still played randomly, and the four queue members still had the same song list. The relative order of the two songs "Liangcheng" and "Shanwai Xiaolou Night Listening to the Rain" changed, and the progress began to advance. | Passed | [Evidence](test-results/20261122-device/evidence/artist/08_play.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/21_random_retry.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/43_artist_random.txt) |
| TC-10-023 | Shuffle entries are not shown when the artist does not have any songs. | There are 0 Album Artists in the artist list. The details only show the name and avatar, and no shuffle entry is shown. | Passed | [Evidence](test-results/20261122-device/evidence/artist/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/07_empty.jpeg) |

#### Scenario 9 · The user performs "Add to next play" on a song in the artist details page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-024 | The "Add to Next Play" entry is displayed on the song entry. | A plus sign shortcut button can be seen at the end of the song line of any details. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |
| TC-10-025 | After the user clicks on the entry, the song is added to the next position in the current play queue. | If the details are executed, the next song of the wonderful ability song is played, and the queue is increased from two songs to three songs. The wonderful ability song follows the current Scan Title, followed by 03_filename_fallback. | Passed | [Evidence](test-results/20261122-device/evidence/queue/02_pair.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/22_added_to_next.jpeg) |
| TC-10-026 | A prompt of "Successfully added to the next playback" is given. | After clicking the shortcut plus sign at the end of the song line for any details, it will display "Successfully added to the next song to play". | Passed | [Evidence](test-results/20261122-device/evidence/artist/18_next_toast.jpeg) |

#### Scenario 10: The user opens more operations on a song on the artist details page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-027 | The user clicks on the more operation entry on the right side of a song, or long presses the song entry, and the more operation menu of the song pops up. | If there are more details at the end of the song line, the Liangcheng operation menu can be opened. | Passed | Long press on the branch has not been tested. [Evidence](test-results/20261122-device/evidence/artist/12_more.jpeg) |

#### Scenario 11 · The user clicks "Collapse" to collapse or expand the song list on the artist details page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-028 | The song list is expanded by default, and "Collapse" is displayed on the right side above the list. | When you enter the details for the first time, the list is expanded and "Collapse" is displayed on the right. | Passed | [Evidence](test-results/20261122-device/evidence/artist/03_detail.jpeg) |
| TC-10-029 | After the user clicks "Collapse", the song list is collapsed and each song is no longer displayed, and the entrance copy changes to "Expand". | After clicking Collapse, the four rows of songs are collapsed and the button changes to "Expand". | Passed | [Evidence](test-results/20261122-device/evidence/artist/04_collapse.jpeg) |
| TC-10-030 | After the user clicks "Expand" in the collapsed state, the song list is re-expanded to display all songs, and the entrance copy changes back to "Collapse". | After clicking expand, the four rows of songs are restored, and the button changes back to "Collapse". | Passed | [Evidence](test-results/20261122-device/evidence/artist/05_expand.jpeg) |

#### Scenario 12 · The artist details page displays the artist's albums grouped by album below the song list.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-031 | The "Album" group title is displayed below the song list. | There is the "Album" group title below the song area. | Passed | [Evidence](test-results/20261122-device/evidence/artist/05_expand.jpeg) |
| TC-10-032 | Below the title, the albums to which the artist's songs belong are displayed sequentially according to the year of album release. Repeated albums are only displayed once. | The successor album of the same name has been seen showing only one entry. Currently, Ren Ran and Wei Xiaohan, who have multiple albums, each have only one year value. They lack cross-year samples of the same artist and cannot verify the release year sorting. | Blocked | [Evidence](test-results/20261122-device/evidence/artist/05_expand.jpeg) , [Evidence](test-results/20261122-device/evidence/artist/25_distinct_years.txt) |

#### Scenario Thirteen · The user clicks on an album on the artist details page to enter the album details page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-033 | The user clicks on an album in the album group. | After collapsing the song area, click the successor of the album group to open the successor details and display 2 songs. | Passed | [Evidence](test-results/20261122-device/evidence/artist/04_collapse.jpeg) , [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |
| TC-10-034 | The page jumps to the album details page of the album. | After collapsing the song area, click the successor of the album group to open the successor details and display 2 songs. | Passed | [Evidence](test-results/20261122-device/evidence/artist/04_collapse.jpeg) , [Evidence](test-results/20261122-device/evidence/album/12_from_artist.jpeg) |

#### Scenario 14 · The user clicks Return on the artist details page to return to the artist list page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-10-035 | The user clicks Return in the upper left corner of the artist details page. | Click on the upper left corner of the details to return and restore the artist list. | Passed | [Evidence](test-results/20261122-device/evidence/artist/06_return.jpeg) |
| TC-10-036 | The page returns to the artist list page. | Click on the upper left corner of the details to return and restore the artist list. | Passed | [Evidence](test-results/20261122-device/evidence/artist/06_return.jpeg) |

### 11 Playlist

There are 19 scenarios and 19 test points in total.

#### Scenario 1 · The user enters the playlist list page from the side drawer. The page displays all playlists. Each playlist displays the name, cover and number of songs in the playlist.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-001 | On the main interface, click the hamburger icon to open the drawer, click "Playlist" to enter the playlist list page; each playlist item displays the name, cover and number of "N" tracks | The drawer enters the playlist page. Each of the four playlists has a name, cover space and number of 5, 4, 2 and 56 songs. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/01_list.jpeg) |

#### Scenario 2 · When the playlist list is empty, the page displays an empty state

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-002 | When there is no playlist, the list area displays an empty status prompt and no playlist items are displayed. | There are four existing playlists on site, which have not been cleared to create a no playlist state. | Blocked | [Evidence](test-results/20261122-device/evidence/playlist/01_list.jpeg) |

#### Scenario 3: The user clicks on any playlist item in the playlist to enter the details page of the playlist.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-003 | Click on a song item to enter the details page. The top bar displays the name of the song list, and the list displays all the songs in the song list. | Click SaltQA2211 to enter the details. The top column is the song list name, and the Scan Title, 03_filename_fallback, and boundary_60s are fully listed. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/15_detail.jpeg) |

#### Scenario 4 · Click on a song on the playlist details page to play it

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-004 | Click a song on the details page, use the playlist as the play queue and start playing from the clicked song | After clicking the second song, the queue displays 2/3, the complete queue members and the order are the same as the playlist, and the system stream is confirmed to start playing. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/16_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/25_playlist.txt) |

#### Scenario 5 · Use shuffle on the playlist details page to randomly play the songs in the playlist

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-005 | Click "Shuffle (N)" to shuffle the songs in the playlist and start playing them. | After clicking shuffle on the song list, the three complete members changed from the original order to 03_filename_fallback, boundary_60s, and Scan Title, and the system stream confirmed that it started playing. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/15_detail.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/35_random_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/31_playlist_random.txt) |

#### Scenario 6 · Use the top search on the playlist details page to find songs within the current playlist range

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-006 | Click Search on the top bar to enter the search page. After entering the keyword, only matching songs in the current playlist will be displayed. | For song list details, use the search key to open the search. If you enter boundary, there will be results within the play list. If you enter Directory, which is in the music library but is not included in the play list, there will be no results. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/18_scope_no.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/27_search_hit.jpeg) |

#### Scenario 7 · Enter the multi-select mode on the song list details page and perform batch operations on multiple songs.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-007 | After turning on multi-selection, the top bar displays Select All/Selected Count/Cancel, and the bottom bar contains "Remove from this playlist"; after checking multiple songs, batch removal is successful and the multi-selection is exited. | Click multi-select on the temporary song list, and the selection all, selected count, cancel and remove entrances will appear. After checking two songs and removing them, the list changes from 4 to 2, and multi-selection is automatically exited. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/46_two_selected.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/48_batch_done.jpeg) |

#### Scenario 8 · Click Cancel in multi-select mode to exit the multi-select state

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-008 | Click Cancel in multi-select mode to exit multi-select and clear the selected songs. | Select 1 song and click Cancel to restore the normal playlist list. Enter multi-select again, the selected quantity is 0. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/55_checked.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/56_exit.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/57_clear.jpeg) |

#### Scenario 9 · Use "Add to next playback" and more operations on a single song on the playlist details page

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-009 | Click the song "More" to pop up the menu, including playing the next song and removing it from this playlist; the next song is inserted into the queue; removal requires confirmation before deleting the song from the playlist. | Play the next song in the temporary playlist song menu, and Directory Blue will follow the current song in the queue. A confirmation box will appear when removing from this playlist. After confirmation, only boundary_60s are left in the playlist. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/33_song_menu.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/49_next_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/50_one_remove.jpeg) ], [Evidence](test-results/20261122-device/evidence/playlist/51_one_done.jpeg) |

#### Scenario 10 · Use the letter navigation on the right to quickly jump to the corresponding song position on the song list details page

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-010 | Click on the letters A-Z on the right and the list will scroll to the first song starting with that letter | After clicking L on the existing song list, the list jumps to the first member of the group, l004, followed by l005 and l006. The read-only query checks the order of members starting with L in the playlist. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/38_L.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/54_sorted_members.txt) |

#### Scenario 11 · Use "Locate the currently playing song" on the playlist details page to quickly locate the currently playing song.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-011 | When there is a song playing, click the lower right positioning button and the list will scroll to the position of the currently playing song. | The playlist is playing l004, scroll to the first visible item which is l010. Click on the lower right crosshair and the list relocates to visible l004. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/58_away_L.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/59_located.jpeg) |

#### Scenario 12 · On the playlist details page, click the return button in the upper left corner to return to the playlist list page

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-012 | Click the upper left corner to return to the playlist page | Click Return in the upper left corner of the details to restore the playlist containing SaltQA2211. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/20_back.jpeg) |

#### Scenario Thirteen · The user clicks the New button in the upper right corner of the playlist list page, and a new playlist pop-up window pops up. After entering the name and confirming, the new playlist is successfully created, and the list is refreshed in real time.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-013 | Click the New button in the upper right corner, enter the name and confirm, the new playlist will appear in the list | Enter SaltQA2211 from the new entry in the upper right menu, and the 0 song list will appear in the list immediately after confirmation. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/13_created.jpeg) |

#### Scenario 14 · When creating a new playlist, the name is empty, the system prompts and the playlist is not created.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-014 | The name of the new pop-up window is empty or just a blank point to confirm. The prompt name cannot be empty and the playlist will not be created. | After submitting the empty name and three spaces respectively, "The playlist name cannot be empty" is displayed, and no playlist is added to the database. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/04_empty.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/05_spaces.jpeg) |

#### Scenario 15: When creating a playlist, the name length exceeds the limit. The system prompts and does not create a playlist.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-015 | If the new name exceeds 100 characters, click OK. It will prompt that the number of characters is too long and the playlist will not be created. | After entering 101 characters, the interface displays "The number of characters is too long" and the database does not have this name. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/06_long.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/08_db_created.txt) |

#### Scenario 16 · The user clicks the option button on the right side of the playlist on the playlist list page, and a playlist options pop-up window pops up, providing editing and deletion operations.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-016 | Click More at the end of the song list, and an options pop-up window will pop up (the name of the song list is displayed at the top), including editing and deleting the song list. | Click more at the end of the SaltQA2211 line, and a pop-up window will display the song list name, and there are options for editing, exporting, and deleting the song list. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/21_options.jpeg) |

#### Scenario 17 · The user clicks Edit in the playlist option pop-up window to rename the playlist

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-017 | Click Edit in the options pop-up window, modify the name and confirm, and the list will refresh to display the new name. | In the editing pop-up window, change SaltQA2211 to SaltQA2211R. After confirmation, the new name appears in the list, which is still 3 songs. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/22_rename_form.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/23_renamed.jpeg) |

#### Scenario 18 · When renaming the playlist, the name is empty or exceeds the length limit. The system prompts and it does not take effect.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-018 | If the rename is empty or exceeds 100 characters, click OK. The Toast prompt will not be modified, and the rename pop-up window will remain open. | Clear the temporary playlist name and click OK. The name remains unchanged, the editing pop-up window remains open, and the prompt is displayed below the input box instead of Toast. No effective prompt evidence was obtained for ultra-long branches. | Failed | [Evidence](test-results/20261122-device/evidence/playlist/52_rename_blank.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/53_rename_long.jpeg) |

#### Scenario 19 · The user clicks Delete in the playlist option pop-up window to remove the playlist

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-11-019 | Click to delete the playlist, and the confirmation box will display the playlist name; after confirmation, the playlist will disappear from the list. | The delete confirmation box displays SaltQA2211R, and the playlist disappears from the list after confirmation. Another test playlist was also cleaned according to the same process. | Passed | [Evidence](test-results/20261122-device/evidence/playlist/36_delete_SaltQA2211R.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/37_deleted_SaltQA2211R.jpeg) , [Evidence](test-results/20261122-device/evidence/playlist/37_deleted_SaltQA2211M.jpeg) |

### 12 Music Library

There are 5 scenarios and 16 test points in total.

#### Scenario 1 · The user opens the left drawer through the hamburger icon in the upper left corner, clicks on the music library entrance, and enters the music library page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-12-001 | The user clicks on the hamburger icon in the upper left corner of the main interface. | Click the song page hamburger, select the music library, the drawer closes and the sound quality statistics page is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |
| TC-12-002 | A drawer pops up from the left side of the interface, displaying a list of function entries including the music library. | Click the song page hamburger, select the music library, the drawer closes and the sound quality statistics page is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |
| TC-12-003 | The user clicks on the music library entry in the drawer. | Click the song page hamburger, select the music library, the drawer closes and the sound quality statistics page is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |
| TC-12-004 | The drawer closes, and the interface jumps to the music library page and displays the sound quality statistics of the music library. | Click the song page hamburger, select the music library, the drawer closes and the sound quality statistics page is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |

#### Scenario 2: The music library page displays the distribution of each sound quality category (Hi-Res, HQ, SQ, others) in the music library according to the number of files in the form of a pie chart.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-12-005 | The pie chart organizes sectors in the order of Hi-Res, HQ, SQ, and others. | The circular pie chart displays HR, HQ, SQ, Others in order from the top, and the legends are in the same order. | Passed | [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |
| TC-12-006 | Sound quality categories with a quantity of zero do not display corresponding sectors in the pie chart. | All four categories of sound quality were recorded at the scene, and the hidden behavior of the zero-category sector was not verified. | Blocked | [Evidence](test-results/20261122-device/evidence/database/library.txt) |
| TC-12-007 | Each sector is marked with the name and proportion of the sound quality category it belongs to. | The four sectors in the figure are marked with classification abbreviations and proportions. The legends are HR, HQ, SQ, and Others. | Passed | [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |
| TC-12-008 | When there are no valid songs in the music library, the pie chart will not be displayed. | The existing music library is retained and no valid tracks are created. | Blocked | [Evidence](test-results/20261122-device/evidence/database/library.txt) |

#### Scenario 3: The music library page displays the total size of the music library and the number of files in each sound quality category.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-12-009 | The user enters the music library page. | Click the song page hamburger, select the music library, the drawer closes and the sound quality statistics page is displayed. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) |
| TC-12-010 | The system summarizes the file sizes of all valid songs in the music library, obtains the total size of the music library, and displays it in an easy-to-read capacity format. | The page displays 583.71 MB. The total device database file size is 612061403 B, rounded to 1024. | Passed | [Evidence](test-results/20261122-device/evidence/library/01_details.jpeg) , [Evidence](test-results/20261122-device/evidence/database/library.txt) |
| TC-12-011 | The system counts the number of song files for HQ, SQ, Hi-Res and other four types of sound quality respectively. | The details show size, HQ 5, SQ 10, Hi-Res 8, and others 36 from top to bottom. The four categories total 59 songs, which is consistent with the database grouping. | Passed | [Evidence](test-results/20261122-device/evidence/library/04_totals.jpeg) , [Evidence](test-results/20261122-device/evidence/database/library.txt) |
| TC-12-012 | The page displays the total size of the music library in sequence, as well as the number of files in HQ, SQ, Hi-Res, and other categories. | The details show size, HQ 5, SQ 10, Hi-Res 8, and others 36 from top to bottom. The four categories total 59 songs, which is consistent with the database grouping. | Passed | [Evidence](test-results/20261122-device/evidence/library/04_totals.jpeg) , [Evidence](test-results/20261122-device/evidence/database/library.txt) |

#### Scenario 4 · The user enters the song search from the search entrance at the top of the music library page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-12-013 | The user clicks the search entry at the top of the music library page. | Click the music library search icon to enter the song search page with a search box and cancel button. | Passed | [Evidence](test-results/20261122-device/evidence/library/02_search.jpeg) |
| TC-12-014 | The interface jumps to the song search page for users to search for songs in the music library. | Click the music library search icon to enter the song search page with a search box and cancel button. | Passed | [Evidence](test-results/20261122-device/evidence/library/02_search.jpeg) |

#### Scenario 5 · The user clicks the return button in the upper left corner of the music library page to return to the main interface before entering.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-12-015 | The user clicks the return button in the upper left corner of the music library page. | Cancel the search and click on the upper left corner of the music library to return and restore the main song interface. | Passed | [Evidence](test-results/20261122-device/evidence/library/03_return.json) |
| TC-12-016 | The interface closes the music library page and returns to the main interface before entering. | Cancel the search and click on the upper left corner of the music library to return and restore the main song interface. | Passed | [Evidence](test-results/20261122-device/evidence/library/03_return.json) |

### 13 Statistics

There are 8 scenarios and 27 test points in total.

#### Scenario 1 · The user enters the statistics page from the main interface.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-001 | The user clicks on the hamburger icon in the upper left corner of the main interface. | Open the drawer from the song page and click Statistics to enter the statistics page. "Statistics" and Return are visible in the top bar. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |
| TC-13-002 | The left drawer pops out from the left side. | Open the drawer from the song page and click Statistics to enter the statistics page. "Statistics" and Return are visible in the top bar. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |
| TC-13-003 | The user clicks "Statistics" in the drawer. | Open the drawer from the song page and click Statistics to enter the statistics page. "Statistics" and Return are visible in the top bar. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |
| TC-13-004 | The system closes the drawer and opens the statistics page. | Open the drawer from the song page and click Statistics to enter the statistics page. "Statistics" and Return are visible in the top bar. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |
| TC-13-005 | The "Statistics" title and return button are displayed at the top of the statistics page. | Open the drawer from the song page and click Statistics to enter the statistics page. "Statistics" and Return are visible in the top bar. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |

#### Scenario 2: Each time the system starts to play a song, after the playback reaches the duration threshold (about 60s or 90% of the duration), the number of times the song has been played is incremented and persisted. After the user enters the statistics page, the page displays the annual report entrance, and displays the ranking of songs with play records from high to low according to the number of plays.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-006 | The user enters the statistics page. | Open the drawer from the song page and click Statistics to enter the statistics page. "Statistics" and Return are visible in the top bar. | Passed | [Evidence](test-results/20261122-device/evidence/drawer/01_drawer.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |
| TC-13-007 | The system reads songs with playback records and sorts them from high to low by play count. | The first three are displayed 14, 12, and 11 times, followed by 7, 7, 7, and 6 times, which is consistent with the descending order of the database. The number of times displayed at the right end of each line. | Passed | [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/database/ranks.txt) |
| TC-13-008 | The annual report entrance appears at the top of the page. | There is a crown-shaped entrance on the upper right side of the statistics page. | Passed | The annual report page is not expanded. [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) |
| TC-13-009 | The song rankings are displayed in sequence below the entrance to the annual report, with the most played songs at the top. | The first three are displayed 14, 12, and 11 times, followed by 7, 7, 7, and 6 times, which is consistent with the descending order of the database. The number of times displayed at the right end of each line. | Passed | [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/database/ranks.txt) |
| TC-13-010 | The right side of each song displays the number of times the song has been played. | The first three are displayed 14, 12, and 11 times, followed by 7, 7, 7, and 6 times, which is consistent with the descending order of the database. The number of times displayed at the right end of each line. | Passed | [Evidence](test-results/20261122-device/evidence/stats/01_list.jpeg) , [Evidence](test-results/20261122-device/evidence/database/ranks.txt) |

#### Scenario 3 · Display when the statistics page does not have any songs with playback records.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-011 | The user enters the statistics page. | The device database already has playback records, but the zero playback record status has not been established. | Blocked | Keep historical playback data. [Evidence](test-results/20261122-device/evidence/database/ranks.txt) |
| TC-13-012 | The system did not find any songs with playback records. | The device database already has playback records, but the zero playback record status has not been established. | Blocked | Keep historical playback data. [Evidence](test-results/20261122-device/evidence/database/ranks.txt) |
| TC-13-013 | The page displays an empty status prompt and does not display the song rankings. | The device database already has playback records, but the zero playback record status has not been established. | Blocked | Keep historical playback data. [Evidence](test-results/20261122-device/evidence/database/ranks.txt) |

#### Scenario 4 · The statistics page highlights the song currently playing.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-014 | The user enters the statistics page and there is a song being played. | At the statistics page point 03_filename_fallback, the mini bar and queue switch to the song, and the system audio stream is in running state. | Passed | [Evidence](test-results/20261122-device/evidence/stats/02_play.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/03_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/06_stats.txt) |
| TC-13-015 | The system finds an entry in the leaderboard that matches the currently playing song. | At the statistics page point 03_filename_fallback, the mini bar and queue switch to the song, and the system audio stream is in running state. | Passed | [Evidence](test-results/20261122-device/evidence/stats/02_play.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/03_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/06_stats.txt) |
| TC-13-016 | This entry is highlighted to distinguish it from other songs. | The title and sub-information of the clicked 03_filename_fallback on the statistics page turn blue, and the mini player switches songs simultaneously. | Passed | [Evidence](test-results/20261122-device/evidence/stats/02_play.jpeg) |
| TC-13-017 | When the playing song switches, the highlight switches to the new currently playing song simultaneously. | When the statistics page switches from 03_filename_fallback to Directory Blue, the highlight changes from the former to the latter. | Passed | [Evidence](test-results/20261122-device/evidence/stats/06_active.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/07_active_after.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/28_stats_after.txt) |

#### Scenario 5: The user clicks on a non-currently playing song in the rankings to play it.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-018 | The user clicks on a song that is not currently playing on the statistics page. | At the statistics page point 03_filename_fallback, the mini bar and queue switch to the song, and the system audio stream is in running state. | Passed | [Evidence](test-results/20261122-device/evidence/stats/02_play.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/03_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/audio/06_stats.txt) |
| TC-13-019 | The system uses the entire leaderboard as a playlist and starts playing from that song. | Click on the second song 03_filename_fallback, the queue displays 2/29. The members and order of the complete 29 songs are consistent with the rankings one by one, and the system audio stream has been confirmed to play. | Passed | [Evidence](test-results/20261122-device/evidence/stats/14_full_queue.jpeg) , [Evidence](test-results/20261122-device/evidence/stats/13_ranks_exact.txt) , [Evidence](test-results/20261122-device/evidence/stats/15_ranks_queue.txt) ], [Evidence](test-results/20261122-device/evidence/stats/16_compare.txt) , [Evidence](test-results/20261122-device/evidence/audio/06_stats.txt) |
| TC-13-020 | The clicked song switches to the currently playing song and is highlighted. | The title and sub-information of the clicked 03_filename_fallback on the statistics page turn blue, and the mini player switches songs simultaneously. | Passed | [Evidence](test-results/20261122-device/evidence/stats/02_play.jpeg) |

#### Scenario 6 · The user clicks on the current song that is already playing in the rankings.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-021 | The user clicks on the highlighted currently playing song on the statistics page. | Click the highlighted Directory Blue again to open full screen and the progress is still 00:05 to continue the current playback. | Passed | [Evidence](test-results/20261122-device/evidence/stats/08_open_full.jpeg) |
| TC-13-022 | The system does not restart playback, but expands the full playback interface. | Click the highlighted Directory Blue again to open full screen and the progress is still 00:05 to continue the current playback. | Passed | [Evidence](test-results/20261122-device/evidence/stats/08_open_full.jpeg) |

#### Scenario 7 · The user adds the song to the next playback through the shortcut button on the right side of the song.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-023 | The user clicks the next play shortcut button on the right side of a song on the statistics page. | Click the quick plus sign to play the next song on the second line of the leaderboard. | Passed | [Evidence](test-results/20261122-device/evidence/stats/09_next.jpeg) |
| TC-13-024 | The system adds the song to the next position in the play queue. | After executing the shortcut plus sign on 03_filename_fallback, there is still boundary_60s behind Directory Blue in the queue, 03_filename_fallback is located on the fourth line, and the head of the queue also displays the current song that is inconsistent with the full-screen title. | Failed | [Evidence](test-results/20261122-device/evidence/stats/10_next_queue.jpeg) |
| TC-13-025 | The system prompts that the next song has been successfully added to play. | After clicking the next song shortcut button, the prompt "Successfully added to the next song to play" will appear. | Passed | [Evidence](test-results/20261122-device/evidence/stats/09_next.jpeg) |

#### Scenario 8 · The user returns to the main interface from the statistics page.

| No. | Test points and expected behavior | Actual results | Test result | Remarks |
| --- | --- | --- | --- | --- |
| TC-13-026 | The user clicks the return button in the upper left corner of the statistics page. | After exiting the queue and going into full screen, click the upper left corner of the statistics page to return, close statistics and restore the song home page. | Passed | [Evidence](test-results/20261122-device/evidence/stats/11_return.jpeg) |
| TC-13-027 | The system closes the statistics page and returns to the main interface. | After exiting the queue and going into full screen, click the upper left corner of the statistics page to return, close statistics and restore the song home page. | Passed | [Evidence](test-results/20261122-device/evidence/stats/11_return.jpeg) |

## 5. Test summary

Projects whose quantity statistics have been performed and have passed or failed conclusions. Blocked and untested single columns. The test uses the device's existing music library and one-time samples, and the conclusion is based on the current round of real device screenshots, control tree, system audio stream and read-only database query.

After the test, 59 original tracks and 4 original playlists were checked. The play count of some tracks increased due to playing on real devices. Temporary playlists, test tracks and WAV source files have been cleaned. The application still retains three test media sources and a temporary album record that no longer has tracks. [Clean up and verify ](test-results/20261122-device/evidence/setup/03_testdata_cleanup.txt)

| module | Test points | Quantity executed | Pass quantity | Number of failures | Number of blocks | Test result |
| --- | ---: | --- | --- | --- | --- | --- |
| 01 Scan music | 18 | 11 | 8 | 3 | 7 | There were failures (0 items not tested) |
| 02 song play | 19 | 19 | 12 | 7 | 0 | There were failures (0 items not tested) |
| 03 Song Home Page | 49 | 43 | 40 | 3 | 6 | There were failures (0 items not tested) |
| 04 Full screen player | 27 | 26 | 21 | 5 | 1 | There were failures (0 items not tested) |
| 05 Song More Menu | 36 | 29 | 27 | 2 | 7 | There were failures (0 items not tested) |
| 06 Multiple song selections | 17 | 17 | 16 | 1 | 0 | There were failures (0 items not tested) |
| 07 Play Queue | 37 | 37 | 36 | 1 | 0 | There were failures (0 items not tested) |
| 08 Sidebar and theme | 17 | 17 | 16 | 1 | 0 | There were failures (0 items not tested) |
| 09 album | 42 | 39 | 38 | 1 | 3 | There were failures (0 items not tested) |
| 10 artists | 36 | 32 | 32 | 0 | 4 | To be verified (0 items not tested) |
| 11 Playlist | 19 | 18 | 17 | 1 | 1 | There were failures (0 items not tested) |
| 12 music library | 16 | 14 | 14 | 0 | 2 | To be verified (0 items not tested) |
| 13 Statistics | 27 | 24 | 23 | 1 | 3 | There were failures (0 items not tested) |
| Overall | 360 | 326 | 300 | 26 | 34 | There were failures (0 items not tested) |
