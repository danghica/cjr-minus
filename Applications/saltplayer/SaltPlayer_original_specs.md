# SaltPlayer Comprehensive Requirements Specification

SaltPlayer supports scanning and importing local music, browsing songs, albums and artists, and managing playlists and playback queues. Users can control playback through the mini player, full-screen player or system media notifications, switch themes, and view the sound quality distribution and song playback statistics of the music library.

## Scenario 1

### Scenario Overview

Users can expand or collapse the left drawer through the hamburger icon in the upper left corner of the main interface.

### Scenario Steps

- 1. The user clicks the hamburger icon in the upper left corner of the main interface (such as the song homepage).
- 2. When the sidebar is closed, the drawer slides out from the left side of the screen and expands.
- 3. When the sidebar is expanded, click the icon again to collapse the drawer.
- 4. After the drawer is expanded, the exit and "User Interface" quick entrances are displayed at the top, and the songs, albums, artists, playlists, scanned music, music library and statistics entrances are displayed at the bottom.

## Scenario 2

### Scenario Overview

Users enter the corresponding function page through the left drawer.

### Scenario Steps

- 1. After the user opens the application and enters the main interface, he or she can click the hamburger icon in the upper left corner to expand the left drawer, and then click the target navigation item.
- 2. Click "Song" to enter the song homepage. Display the song list page when songs have been imported.
- 3. Click "Album" to enter the album list page.
- 4. Click "Artist" to enter the artist list page.
- 5. Click "Playlist" to enter the playlist list page.
- 6. Click "Scan Music" to enter the scan music page.
- 7. Click "Music Library" to enter the music library page and view the sound quality statistics of the music library.
- 8. Click "Statistics" to enter the statistics page. The "Statistics" title and return button are displayed at the top of the page.
- 9. After the jump is completed, the drawer is retracted and the target page is displayed on the interface.

## Scenario 3

### Scenario Overview

The user closes the application through the exit entrance of the left drawer.

### Scenario Steps

- 1. The user expands the drawer on the left and clicks the exit entrance at the top.
- 2. The system closes the application and exits to the desktop.

## Scenario 4

### Scenario Overview

The user expands or collapses the theme mode selection area in the left drawer.

### Scenario Steps

- 1. The user expands the drawer on the left and clicks "User Interface" at the top.
- 2. Expand the theme mode selection area in the drawer and display three options: "Follow the system", "Light color" and "Dark color". The current mode is marked as selected.
- 3. When you click "User Interface" again, the theme mode selection area is collapsed.

## Scenario 5

### Scenario Overview

After the user selects a theme mode, the app switches themes instantly and saves the selection.

### Scenario Steps

- 1. The user clicks the desired mode in the expanded theme mode selection area.
- 2. When "Follow System" is selected, the application theme will follow the current light or dark setting of the system.
- 3. When "Light" is selected, the app switches to a light theme.
- 4. When "Dark" is selected, the app switches to dark theme.
- 5. The interface appearance is updated immediately, the application saves the selected mode as the default theme at next startup, and closes the theme mode selection area.

## Scenario 6

### Scenario Overview

The song homepage displays a blank page or a song list according to the import status of the music library, and the imported songs are scanned and the covers are loaded on demand during display.

### Scenario Steps

- 1. When entering the song homepage, the hamburger menu icon in the upper left corner and the search icon on the right are displayed at the top of the page.
- 2. When no songs have been imported, a blank song page is displayed, and a "Scan Music" button is provided at the top of the list area.
- 3. After successfully importing songs, the song list displays all successfully scanned songs. Each song item displays cover, title, artist and album information.
- 4. HQ, SQ, Hi-Res and other higher sound quality songs display corresponding logos in the information line.
- 5. Normal sound quality songs do not display the sound quality mark.
- 6. When the scanned and imported songs are displayed on the page such as the song list, the covers are loaded on demand. There is no need to extract or save the covers in advance during the scanning stage.
- 7. The front cover embedded in the audio file will be taken first for the cover.
- 8. When there is no embedded cover, try to read the cover image in the folder where the song is located.
- 9. When neither the embedded cover nor the cover image in the same directory is available, the default song cover icon will be displayed.
- 10. After loading is completed, the cover is displayed on the corresponding song item and cached. The same song reuses the cached cover when scrolling or displaying it again.

## Scenario 7

### Scenario Overview

When no songs are imported, users can directly enter the scanned music page from the blank song page.

### Scenario Steps

- 1. The user opens the app, no songs are currently imported, and enters a blank song page.
- 2. The user clicks the "Scan Music" button at the top of the list area.
- 3. The interface jumps to the scanning music page.

## Scenario 8

### Scenario Overview

After the user starts scanning, check multiple importable files or select all in the file selection pop-up window, and confirm the scan.

### Scenario Steps

- 1. The user clicks "Start Scan" on the scan music page to open the file selection picker pop-up window.
- 2. The pop-up window filters the files provided by the system picker according to rules such as supported audio formats, file size, hidden or blocked folders, etc.
- 3. Only files with extensions mp3, aac, flac, wav, opus, wv, ape, ogg, m4a, alac, aiff, aif are retained. Other formats are not displayed in the list.
- 4. Only keep audio files whose file size reaches a minimum threshold (approximately 1 KB).
- 5. Hidden folders whose names start with "." are not traversed, and the files in these folders are not displayed in the list.
- 6. A pop-up window displays the filtered list of audio files that can be imported, and each item displays the file name and other information.
- 7. Users can check multiple files one by one, or click "Select All" to select all files in the list.
- 8. After clicking Confirm, the file selection pop-up window closes, the scanning progress pop-up box opens, and the system starts scanning the selected files. When using "Select All", all files in the filtered list are scanned.

## Scenario 9

### Scenario Overview

The scanning process parses the song meta information, writes it to the music library after filtering according to settings, and updates the aggregate information.

### Scenario Steps

- 1. After the user confirms in the file selection picker pop-up window, the system reads the selected files one by one and parses the audio tags.
- 2. Extract file path and song title. When the title tag is missing, the file name minus the extension is used as the title.
- 3. Extract artist, album artist, album, composer and track number. When the album label is missing, the folder name is used as the album.
- 4. Extract bitrate, sampling rate, bit depth, duration, year, file size, add time and modification time.
- 5. Format and clean information such as title, artist, album and album artist.
- 6. When "Do not scan audio below 60 seconds" is turned on, songs that are less than 60 seconds in length will be filtered. When the duration cannot be obtained in a specific lossless format and the duration is 0, it is still retained.
- 7. Write the parsed, formatted and filtered song meta information into the song data table of the music library.
- 8. Reconstruct and update aggregate information such as artists, albums, folders, etc. based on the stored songs.

## Scenario 10

### Scenario Overview

The scanning progress pop-up box displays the scanning process in real time, and displays a completion mark after the scanning is completed.

### Scenario Steps

- 1. After the user confirms the selected file and starts scanning, the system opens the scanning progress pop-up box.
- 2. During the scanning, the pop-up box displays the in-progress status, displays the start time of this scanning, and updates the number of scanned songs in real time.
- 3. The pop-up box displays the filtering results during the scanning process, such as the filtering rules and results of "Do not scan audio below 60 seconds", and lists the found song files one by one along with the scanning.
- 4. After the scanning of all selected files is completed, the information list displays "End scan", the pop-up box ends in the ongoing state, and the "OK" button becomes available.

## Scenario 11

### Scenario Overview

When the user clicks "OK" in the scanning progress pop-up box, the system processes it according to the scanning status.

### Scenario Steps

- 1. While the scan is still in progress, if the user clicks "OK", the pop-up box remains open and prompts that the scan is in progress, please wait.
- 2. When the pop-up box displays "End scan", the user clicks "OK" to close the pop-up box and complete the scan.
- 3. The system refreshes the song list and other related pages to display the songs imported by this scan.

## Scenario 12

### Scenario Overview

Users enter song search from the top of the page, and the search scope depends on the entry.

### Scenario Steps

- 1. The user clicks the search icon on the top right of the song list page to enter the song search page, and the search scope is all songs.
- 2. The user clicks the search entry at the top of the music library page to enter the song search page. The search scope is songs in the music library.
- 3. The user clicks the search entry at the top of the playlist details page to enter the search interface. The search scope is the songs in the current playlist.
- 4. After entering keywords in the song list search interface, the system displays matching song results.

## Scenario 13

### Scenario Overview

Users use the letter navigation on the right to quickly locate items in songs, playlists, albums or artist lists.

### Scenario Steps

- 1. When the current sorting rule of the song list supports alphabetical navigation, an alphabetical navigation bar will be displayed on the right. The user drags or clicks the letters, and the list quickly scrolls to the corresponding first song position.
- 2. When the song list is in multi-select mode and the sorting rule supports alphabetical navigation, it can still be positioned in the same way. After positioning, the multi-select mode and selected songs are retained.
- 3. Drag or click the letter of the letter navigation on the right on the song list details page, and the list will scroll to the first song starting with that letter.
- 4. A letter navigation bar is displayed on the right side of the album list page. When the user drags and pauses on a common letter, the list scrolls to the first album whose name begins with that letter.
- 5. When the special symbol item is selected in the album navigation, the first album whose name starts with a non-letter and non-number is located.
- 6. Press and hold on the letter navigation bar on the right side of the artist list page and drag it up or down. The screen will enlarge the current letter and vibrate slightly every time a new letter is changed.
- 7. When ordinary letters are selected in the artist navigation, the list scrolls to the first artist whose first letter in pinyin matches the name.
- 8. When "#" is selected in the artist navigation, locate the first artist whose first character is neither a letter nor a number.
- 9. When no matching entry is found in the album or artist list, the current scroll position is maintained.
- 10. After releasing your finger on the artist navigation bar, the enlarged letters disappear.

## Scenario 14

### Scenario Overview

Users can find the currently playing song in the song list or playlist details through the positioning portal.

### Scenario Steps

- 1. When there is a currently playing song, the song list page displays a positioning icon. After clicking, the list quickly scrolls to the position of the current song.
- 2. When the song being played is in the open playlist, the user clicks "Locate the currently playing song" on the playlist details page, and the list scrolls to the position of the song.

## Scenario 15

### Scenario Overview

The user opens the song's more operation menu through the song entry or full-screen player.

### Scenario Steps

- 1. Click the More button on the right side of the song item on the song list page, and the operation menu of the song will pop up at the bottom.
- 2. Trigger more operation entries for a song item on the album details page or playlist details page, and the operation menu for the song will pop up.
- 3. On the artist details page, click More Entries on the right side of the song item or long press the song item to pop up the operation menu for the song.
- 4. When the user clicks "More" on the full-screen playback interface, the system pops up the operation menu of the currently playing song from the bottom, which is consistent with the menu on the song list page.
- 5. The top of the menu on the song list page and full-screen playback interface displays the song cover, title, "Artist - Album" and the copy button on the right. Menu items include "Add to Playlist", "Play Next", "Share", "Artist", "Album", "Song Information" and "Permanently Delete".
- 6. The operation menu of invalid songs additionally displays "Remove from Music Library".
- 7. The song operation menu on the playlist details page provides operations such as "Add to next playback" and "Remove from playlist".

## Scenario 16

### Scenario Overview

The user adds the specified song to the next playback through the song entry entry or more menu.

### Scenario Steps

- 1. The user triggers "Next song play" on the song entry on the song list page or album details page. The song entry on the artist details page displays the "Add to next playback" entry, which the user can click.
- 2. Users can also click "Play Next" in the song operation menu. The entry in the song operation menu on the song list details page is "Add to Next Play".
- 3. The number of plays and the shortcut button for playing the next song are displayed on the right side of each song on the statistics page. Users can click the shortcut button directly.
- 4. The system inserts the specified song into the next position of the current play queue.
- 5. The song list page, the "Next song played" entrance of the song more menu, the album details page, the artist details page and the statistics page quick entrance will all prompt after the addition is successful. The album details page prompts "Successfully added to the next playback", the artist details page prompts "Successfully added to the next playback", and the statistics page prompts "Successfully added to the next playback".
- 6. After the "Next Play" entry in the song more menu is successfully added, the operation menu is closed.
- 7. In the Android implementation description, the number of plays on the statistics page is fixedly displayed, and the shortcut button for playing the next song only appears when the "Show in the list and add to the next song played" setting item is turned on. This specification requires both to be displayed. After clicking the shortcut button, the next song will be played and a success prompt will be given.

## Scenario 17

### Scenario Overview

Users copy song information via the copy button at the top of the More menu.

### Scenario Steps

- 1. The user clicks the copy button on the top right side of the action menu.
- 2. The system closes the operation menu and pops up the copy option for the user to select the title, file name, artist, album or file path.
- 3. After the user clicks any option, the system copies the corresponding content to the clipboard.

## Scenario 18

### Scenario Overview

Users call system sharing through more menus to share songs.

### Scenario Steps

- 1. The user clicks "Share" in the operation menu.
- 2. The system closes the operation menu, awakens the system to share, and uses the song as the sharing content.

## Scenario 19

### Scenario Overview

Users view song information through the More menu.

### Scenario Steps

- 1. The user clicks "Song Information" in the operation menu.
- 2. The system closes the operation menu and pops up the song information.

## Scenario 20

### Scenario Overview

The user enters the multi-selection mode on the song list page or the song list details page, selects songs, performs batch operations, or exits the multi-selection mode.

### Scenario Steps

- 1. The user clicks the multi-select button in the upper right corner of the song list page, or turns on the multi-select mode on the song list details page. A multi-select operation bar is displayed at the top of the page, and a batch operation bar is displayed at the bottom. Selected quantity, select all and cancel buttons are provided at the top of the song list page, and check boxes are displayed in front of each song item.
- 2. The user selects one or more songs. On the song list page, click a song item or its checkbox to switch the selected state of the song. The selected quantity at the top updates in real time.
- 3. When not all songs are currently selected, the user clicks Select All, and the system selects all songs in the current list. On the playlist details page, the full selection range is the current playlist.
- 4. When all items are currently selected, clicking Select All again will cancel all selections. Both operations update the selected quantity in real time.
- 5. Users can perform batch operations on selected songs in the bottom operation bar. The song list page supports "permanent deletion", "add to playlist" and "play selection queue". The playlist details page supports operations such as removing selected songs from the current playlist. After the operation is completed, exit the multi-select mode and clear the selected status.
- 6. When the user clicks cancel or triggers return, the system exits the multi-select mode and clears all selected states, and the check box in front of the song item on the song list page disappears.

## Scenario 21

### Scenario Overview

The user adds a single song to the target playlist, or adds multiple-selected songs to an existing playlist or creates a new playlist.

### Scenario Steps

- 1. The user clicks "Add to Playlist" in the operation menu of a single song. The system closes the operation menu and pops up a playlist selection pop-up window. The user selects the target playlist and adds the song to the playlist.
- 2. The user selects at least one song in the multi-select mode on the song list page, and then clicks "Add to Playlist". The system pops up the Add to Playlist pop-up window, listing all existing playlists, and the "New Playlist" entry is displayed at the bottom.
- 3. When the user clicks on an existing playlist, the system will add all the selected songs to the playlist, prompt "Added to playlist" and exit the multi-select mode.
- 4. When the user clicks "New Playlist", the system pops up a name input pop-up window.
- 5. After the user enters the playlist name and clicks "OK", the system creates the playlist, refreshes the list added to the playlist pop-up window, and the new playlist is displayed at the top of the list.
- 6. When the user clicks on the new playlist in the refreshed list, the system will add all the selected songs to the playlist and prompt "Added to playlist".
- 7. When the user clicks "Cancel" in the new playlist input pop-up window, regardless of whether the name has been entered, the system will abandon the creation, close the input pop-up window and return to the add to playlist pop-up window.

## Scenario 22

### Scenario Overview

Users can permanently delete a single song from the song more menu or permanently delete selected songs in batches from the song list page.

### Scenario Steps

- 1. The user clicks "Permanently Delete" in the more operation menu of a single song, or selects one or more songs on the song list page and clicks "Permanently Delete" in the batch operation.
- 2. The system pops up a confirmation dialog box, prompting that the target song will be permanently deleted.
- 3. After the user confirms the deletion of a single song, the system permanently deletes the song and closes the more operation menu.
- 4. After the user confirms the batch deletion, the system permanently deletes all selected songs and exits the multi-selection mode.
- 5. When the user cancels, the system closes the confirmation dialog box and keeps the song.

## Scenario 23

### Scenario Overview

The user removes single or multiple songs from the current playlist on the playlist details page.

### Scenario Steps

- 1. The user clicks "Remove from Playlist" in the more operation menu of a single song, and the system pops up a confirmation prompt.
- 2. After the user confirms, the system will remove the song from the current playlist.
- 3. The user turns on the multi-selection mode on the playlist details page, selects one or more songs, and then removes the selected songs from the current playlist through the batch operation bar at the bottom.
- 4. After the batch operation is completed, the system exits the multi-select mode and clears the selected status.

## Scenario 24

### Scenario Overview

The user removes the song from the music library through the more action menu of the disabled song.

### Scenario Steps

- 1. When the current song is an invalid song, the more operation menu will display "Remove from Music Library".
- 2. After the user clicks "Remove from Music Library", the system pops up a removal confirmation dialog box.
- 3. After the user confirms, the system will remove the song from the music library, retain the source file, and refresh the song list, playlist and other related data in real time.
- 4. When the user cancels, the system closes the confirmation dialog box and retains the song records in the music library.

## Scenario 25

### Scenario Overview

Users select songs from the song list, album details, artist details, playlist details or statistical rankings. The system creates a playback queue according to the entry, or expands the playback interface when the current song is selected at the specified entry.

### Scenario Steps

- 1. When the user clicks a song on the song list page, the system uses the entire current song list as the playback queue and starts playing immediately from the position of the clicked song in the list.
- 2. The mini player at the bottom is synchronously updated with the currently playing song. When it was previously in the placeholder state, it switches to the song state, displaying the cover, title, and current lyrics or artist of the song, and the button displays the "pause" icon.
- 3. When you click on a song on the album details page or playlist details page, the system will queue up all the songs in the album or all the songs in the playlist, and start playing from the clicked song.
- 4. When clicking on a song that is not currently playing on the artist details page, the artist's song list will be used as the queue and playback will start from the clicked song.
- 5. When clicking on the currently playing song on the artist details page, expand the bottom playback panel and the current song will not restart playing.
- 6. When clicking on a song that is not currently playing in the statistics ranking list, the entire ranking list will be used as a queue, starting from the clicked song and highlighting the entry.
- 7. When clicking on the highlighted currently playing song in the statistical rankings, the full-screen playback interface will expand and the current song will not restart playing.

## Scenario 26

### Scenario Overview

Song List, Album Details, Artist Details and Statistical Charts highlight the currently playing song in their respective song lists.

### Scenario Steps

- 1. On the song list page, the song item being played is displayed in a highlighted color, with both the title and subtitle highlighted.
- 2. After the song list is displayed on the album details page, the system will compare each song with the currently playing song, and the matching items will be highlighted, while the remaining items will remain in normal style. Highlighted items are updated simultaneously after switching songs.
- 3. When the song list on the artist details page is in the expanded state, if there is a song that is currently playing, the entry will be highlighted in a highlight style.
- 4. When the user enters the statistics page and there is a song being played, the system finds and highlights the matching item in the rankings. After switching songs, the highlights are synchronized to the entries in the rankings that match the new song.

## Scenario 27

### Scenario Overview

The user initiates shuffle playback on the song list page, artist details page or playlist details page, and the system shuffles the songs according to the corresponding list range and starts playing.

### Scenario Steps

- 1. The top of the song list page displays the shuffle entry and the current total number of songs. After the user clicks on the entry, the current song list is scrambled and starts playing randomly, and the mini player at the bottom is synchronously updated with the currently playing song.
- 2. The shuffle entry and the total number of songs by the artist are displayed above the song list on the artist details page. After the user clicks on the entry, all songs of the artist will be played randomly.
- 3. Hide the shuffle entry when the artist has no songs.
- 4. After the user clicks "Shuffle Play" on the song list details page, the current song list will be played randomly.

## Scenario 28

### Scenario Overview

The user creates a play queue from the selected songs in multi-select mode and starts playing.

### Scenario Steps

- 1. The user selects one or more songs in the multi-select mode on the song list page.
- 2. The user clicks the batch operation "Play Selected Queue".
- 3. The system forms a play queue with the selected songs and starts playing, and then exits the multi-select mode.

## Scenario 29

### Scenario Overview

The mini player at the bottom of the song home page displays placeholder information or song information depending on whether there is a song currently playing.

### Scenario Steps

- 1. A mini player is displayed at the bottom of the song homepage, with a cover area on the left and a text area, play/pause button and playlist entry.
- 2. When there is no current song (for example, it has not been played after the application is started, or the play queue is cleared and restored to the initial state), the cover area displays the default cover icon, the title displays the application name "Salt Player", the subtitle displays "Hi~", and the play/pause button displays the "play" icon.
- 3. In the occupied state, clicking the mini player body or the playlist button will not expand the full-screen playback interface or pop up the playback queue panel.
- 4. When there is a currently playing song, the mini player displays the cover and title of the song, and the subtitle displays the current lyric line or artist according to the following conditions.
- 5. When the current progress has a corresponding line of lyrics, the subtitle displays the line of text.
- 6. When the song has no lyrics or the current progress does not have corresponding lyrics, the subtitle displays the artist of the song.
- 7. When the playback progress advances and the current lyrics line changes, the subtitle is refreshed to the latest current lyrics line in real time.

## Scenario 30

### Scenario Overview

The user clicks on the mini player body at the bottom to expand the full-screen playback interface and view current song information and playback controls.

### Scenario Steps

- 1. When there is currently a song being played and the play queue is not empty, the user clicks on the main area of the mini player at the bottom.
- 2. The system expands the full-screen playback interface to display the cover, title, artist and playback progress of the current song.
- 3. The interface provides previous song, play/pause, next song control, as well as playback mode, playlist and more operation entrances.

## Scenario 31

### Scenario Overview

The user switches the playback and pause state of the current song in the mini player, full-screen playback interface or media playback notification.

### Scenario Steps

- 1. When there is a song being played or paused, the user clicks the play/pause button in the mini player or full-screen playback interface at the bottom.
- 2. When a media playback notification is displayed on the notification bar or lock screen, the user can also click the play/pause button in the notification.
- 3. When currently playing, pause the playback and the button will display the "play" icon.
- 4. When currently paused, continue playing and the button will display the "pause" icon.
- 5. After operating through the media playback notification, the content and playback status of the mini player, full-screen playback interface and media playback notification are updated synchronously.

## Scenario 32

### Scenario Overview

Users can switch to the previous or next song through mini-player gestures, full-screen buttons or media playback notifications. After switching songs, the relevant playback information is refreshed synchronously.

### Scenario Steps

- 1. When there is a song being played, slide to the right in the main area of the mini player to switch to the previous song and play it.
- 2. When there is a song being played, slide left in the main area of the mini player to switch to the next song and play it.
- 3. Click the previous or next song button on the full-screen playback interface to switch to the corresponding song and play it.
- 4. When a media playback notification is displayed on the notification bar or lock screen, the user clicks the previous or next song button in the notification to switch to the corresponding song and play it.
- 5. After switching songs through the media playback notification, the content and playback status of the mini player, full-screen playback interface and media playback notification will be updated synchronously.
- 6. After sliding to switch songs through the mini player, the cover, title, subtitle, playback status and list highlight of the mini player are updated simultaneously.
- 7. After switching the current song through the previous song, next song, playlist song selection or automatic song switching, the cover, title, artist and playback progress of the full-screen playback interface are synchronized with the new song information.
- 8. The audio information of the playback information panel, the album and the artists involved in the creation, and the song title, artist, lyric content and source tag of the lyrics page are updated simultaneously with the information of the new song.

## Scenario 33

### Scenario Overview

Users can switch playback modes in the full-screen playback interface or playlist panel.

### Scenario Steps

- 1. The mode button at the bottom of the playlist panel displays the current mode name. The user clicks this button or the playback mode entry of the full-screen playback interface.
- 2. The system switches in the order of "sequential loop → repeat one → shuffle → sequential loop". Sequential loops are repeat alls.
- 3. The mode icon of the full-screen playback interface is updated to the current mode. The text of the button at the bottom of the playlist panel is updated to the switched mode name "Sequential Loop", "Single Loop" or "Shuffle Play". Subsequent song switching is performed according to the current mode.
- 4. When switching between random mode and non-random mode, the playlist switches between random queue and sequential queue, and re-highlights and positions the currently playing song.

## Scenario 34

### Scenario Overview

The user slides right on the full-screen playback interface to view the playback information panel.

### Scenario Steps

- 1. The user slides right on the full-screen playback interface to enter the playback information panel.
- 2. The panel displays the "Keep screen awake during playback" switch, audio information, "From Album" and "Artists Participating in Creation".
- 3. "From album" displays the cover, album title and album artist of the album to which the current song belongs.
- 4. "Unknown album title" is displayed when the album title is missing.
- 5. "Unknown album artist" is displayed when the album artist is missing.
- 6. "Artists participating in the creation" displays the artist's avatar, name and number of songs of the current song.
- 7. "Unknown artist" is displayed when the artist name is missing.

## Scenario 35

### Scenario Overview

The user switches the screen wake-up setting of the full-screen playback interface in the playback information panel.

### Scenario Steps

- 1. The user clicks the "Keep screen awake during playback interface" switch on the playback information panel, and the system switches and saves the switch state.
- 2. When turned on, the screen will remain on during the full-screen playback interface.
- 3. When closed, the full-screen playback interface stops actively keeping the screen on.

## Scenario 36

### Scenario Overview

The user swipes left on the full-screen playback interface to view the lyrics of the current song.

### Scenario Steps

- 1. The user slides left on the full-screen playback interface to enter the lyrics page.
- 2. The title and artist of the current song are displayed at the top of the lyrics page, and the lyrics are displayed line by line in the middle and the currently playing line is highlighted. The lyrics automatically scroll with the playback progress, and users can also scroll up and down to view them.
- 3. The bottom of the lyrics page displays the lyrics source tag and the lyrics setting entrance.

## Scenario 37

### Scenario Overview

The user opens the lyrics settings on the lyrics page.

### Scenario Steps

- 1. The user clicks on the lyrics setting entrance at the bottom of the lyrics page.
- 2. The system pops up a lyrics setting pop-up window for users to make lyrics-related settings.

## Scenario 38

### Scenario Overview

The system notification bar and lock screen display media playback notifications for the current song.

### Scenario Steps

- 1. When there is a song that is playing or paused, the system notification bar and lock screen display media playback notifications, displaying the current song's cover, title, artist, and previous, play/pause, and next song buttons.
- 2. The play/pause button displays the icon corresponding to the current status. When the song or playback status changes, the cover, title, artist, and play/pause icons in the notification are refreshed simultaneously.

## Scenario 39

### Scenario Overview

Music continues to play when the app retreats to the background or the device screen is turned off, and the system responds to other apps seizing audio focus.

### Scenario Steps

- 1. When there is a song being played, the user will retreat the app to the background or turn off the device screen, and the music will continue to play as a foreground service.
- 2. Media playback notifications persist, and users can still control playback through the notification bar or lock screen.
- 3. During song playback, if another application seizes the audio focus, the application will automatically pause playback or lower the volume.

## Scenario 40

### Scenario Overview

The user opens the playlist panel from the full-screen playback interface or the mini player at the bottom to view the current playback queue.

### Scenario Steps

- 1. The user clicks the playlist button in the bottom control area on the full-screen playback interface, and the interface smoothly switches to the playlist panel.
- 2. The user slides up on the full-screen playback interface and slides out the playlist panel.
- 3. When the user clicks the playlist button on the right side of the mini player at the bottom of the song page, the system checks whether there is a song being played and the queue is not empty.
- 4. When there is a song being played and the queue is not empty, the system expands the full-screen playback interface and switches directly to the playlist panel.
- 5. When there are no songs being played or the queue is empty, the system does not open the playlist panel and keeps the current song page.
- 6. The panel displays all the songs in the current playback queue, with the title and subtitle of each song displayed.
- 7. The top of the panel displays the "Play Queue" title, the cover, title and subtitle of the current song, the "Current Serial Number / Total Queue" progress prompt, and "Swipe down here to return to the playback interface".
- 8. The list uses a highlighted background to identify the currently playing song, and automatically scrolls to make the song visible.

## Scenario 41

### Scenario Overview

The user selects a song in the existing queue in the playlist panel and continues playing the queue from the location of the song.

### Scenario Steps

- 1. The user clicks a song in the queue in the playlist panel.
- 2. The system switches the playback position to the queue position where the song is located and starts playing the song.
- 3. The list highlight then switches to the new currently playing song, and the current song information and progress prompts at the top of the panel are updated simultaneously.

## Scenario 42

### Scenario Overview

The user removes a single song from the playlist panel, and the system handles the playback status based on the removed entry and the remaining content of the queue.

### Scenario Steps

- 1. The user clicks the remove button on the right side of the song entry, and the system removes the song from the current play queue and list.
- 2. When removing a non-currently playing song, the highlights of the remaining songs and the currently playing song remain unchanged, and the current song continues to play. The "Current Serial Number/Total Number of Queues" progress prompt at the top of the panel is updated based on the new queue.
- 3. When the currently playing song is removed and there are other songs in the queue, the system automatically switches to the next song in the queue and starts playing, and the list highlights the new currently playing song.
- 4. When there are no more songs in the queue after removing the currently playing song, the system clears the play queue and returns to the empty state.

## Scenario 43

### Scenario Overview

The user initiates the clearing operation in the playlist panel and decides whether to clear the queue in the confirmation pop-up window.

### Scenario Steps

- 1. The user clicks "Clear" on the top right side of the panel.
- 2. The system pops up a confirmation pop-up window titled "Clear Playlist", asking whether to clear the current playback queue, and providing "OK" and "Cancel" buttons.
- 3. When the user clicks "OK", the system clears the entire playback queue and returns it to the empty state, and closes the confirmation pop-up window.
- 4. When the user clicks "Cancel", the system retains the current play queue, closes the confirmation pop-up window and returns to the playlist panel.

## Scenario 44

### Scenario Overview

The user returns to the full-screen playback interface through gestures or clicks at the top of the playlist panel.

### Scenario Steps

- 1. "Swipe down here to return to the playback interface" is displayed at the top of the panel.
- 2. The user swipes down on the top area of the panel, or clicks on the top area.
- 3. The interface smoothly switches from the playlist panel back to the full-screen playback interface.

## Scenario 45

### Scenario Overview

Users browse the album list and view information about each album.

### Scenario Steps

- 1. The user enters the album list page, which displays all albums in a grid.
- 2. Each album item displays cover, title, year, number of songs and album artist.
- 3. When the album name is empty, "Unknown Album" is displayed in a faded style.
- 4. When the year is unknown, the year of the album item is omitted.
- 5. When there is no album, the page displays an empty content prompt.

## Scenario 46

### Scenario Overview

The user opens the album list settings and selects how the albums are sorted.

### Scenario Steps

- 1. The user clicks the settings button in the upper left corner of the album list page. A pop-up window displays the sorting options and identifies the currently effective settings. The minimum number of columns option is displayed according to the current sorting method.
- 2. When "Title" is selected, the albums are sorted by title.
- 3. When "Year" is selected, the albums are grouped by year from newest to oldest, with year as the group header. Groups with unknown years use "unknown" as the group header.
- 4. When "Quantity" is selected, the albums will be sorted from most to least by the number of songs they contain.
- 5. The selected sorting takes effect immediately and is recorded as the default sorting the next time you enter the list.

## Scenario 47

### Scenario Overview

User adjusts the minimum number of columns for the grid in the album list settings.

### Scenario Steps

- 1. Open the album list setting pop-up window.
- 2. When the sorting method is "Title" or "Quantity", the pop-up window displays the minimum number of columns options 2, 3, and 4.
- 3. When the sorting method is "Year", the pop-up window hides the minimum number of columns option.
- 4. After selecting the minimum number of columns, the list is instantly rearranged in a grid layout with no less than the selected number of columns, and the selected settings are remembered.

## Scenario 48

### Scenario Overview

Users can enter the album details from the album list, artist details or current song to view album information, songs grouped by disc and artists involved in the creation.

### Scenario Steps

- 1. Click the album item in the album list, or click an album in the "Album" group on the artist details page to enter the corresponding album details.
- 2. Click "Album" in the song more operation menu. The system will close the menu and enter the details of the album to which the song belongs.
- 3. Click "From Album" in the playback information panel of the full-screen player to enter the details of the album to which the currently playing song belongs.
- 4. The page loads the album data, and the album cover, name and album artist are displayed at the top.
- 5. "Unknown album" is displayed when the album name is empty. If the album artist is empty, "Unknown Artist" is displayed.
- 6. The sound quality specifications label at the top shows the bit depth and sampling rate, such as "24 bits" and "48000 Hz". Hide an item when its value is zero.
- 7. When the sound quality is high resolution, an additional high resolution logo will be displayed.
- 8. The three-column information area displays the total number of songs in the album, the total duration of the entire album, and the year. Use placeholder when year is unknown.
- 9. Below the three-column information area, the song groups are displayed in order by disc number, and the songs in each group are listed in sequence.
- 10. Groups with valid disc numbers display a group header above the group, including the disc number identifier (such as "DISC 1"), the number of songs on the disc, and the total duration.
- 11. Groups without disc numbers display songs directly without group headers.
- 12. The "Artists Participating in Creation" block and artist list are displayed below the song list.

## Scenario 49

### Scenario Overview

Users browse the artist list and view each artist's profile picture, title, and number of songs.

### Scenario Steps

- 1. The user enters the artist list page, which displays all artists from top to bottom.
- 2. The artist's avatar is displayed on the left side of each item, and the default cover image is displayed when no avatar is available.
- 3. Each item displays the artist name and the number of songs below. When the name is empty, "Unknown Artist" is displayed in a light, faded style.

## Scenario 50

### Scenario Overview

Users enter artist details from the artist list, album details or current song, and browse the artist's information, songs and albums.

### Scenario Steps

- 1. Click an artist in the artist list, or click an artist in "Artists Participating in Creation" on the album details page or playback information panel to enter the artist's details.
- 2. Users can also click "Artist" in the song's more operation menu.
- 3. When the song has only one artist, the system closes the menu and directly opens the artist's details.
- 4. When a song has multiple artists, the system closes the menu and pops up an artist selection pop-up window. The user enters the corresponding details after selecting.
- 5. When the song has no artist, the page will keep the current position after clicking the menu item.
- 6. The details page loads the artist's information, songs and albums. The artist's avatar is displayed in the center at the top, and the default cover image is displayed when no avatar is available.
- 7. Display the name in the center below the avatar. When the name is empty, "Unknown Artist" is displayed in a light, faded style.
- 8. When the song list is expanded, all songs of the artist and the cover, title and sub-information of each song are displayed.
- 9. The "Album" group is displayed below the song list, and the albums to which the artist's songs belong are displayed sequentially according to the year of release. The same album is only displayed once.

## Scenario 51

### Scenario Overview

Users collapse or expand the song list on the artist details page.

### Scenario Steps

- 1. The song list is expanded by default, and "Collapse" is displayed on the right side above the list.
- 2. The user clicks "Collapse" to collapse the song list, and the entry changes to "Expand".
- 3. Click "Expand" when the list is collapsed to re-display all songs and return the entry to "Collapse".

## Scenario 52

### Scenario Overview

The playlist list displays existing playlists, and displays an empty status when there is no playlist.

### Scenario Steps

- 1. After entering the playlist list page, the system lists all existing playlists. Each playlist item displays the title, cover and number of songs.
- 2. When there is currently no playlist, the system displays an empty status prompt in the list area and does not display playlist items.

## Scenario 53

### Scenario Overview

The user enters the playlist details from the playlist list and views the songs in the playlist.

### Scenario Steps

- 1. The user clicks on a playlist item in the playlist list.
- 2. The system jumps to the details page of the playlist. The name of the playlist is displayed at the top, and all the songs in the playlist are displayed in the list.

## Scenario 54

### Scenario Overview

The user opens the playlist options pop-up window to view the edit and delete entries.

### Scenario Steps

- 1. The user clicks the option button on the right side of a playlist item on the playlist list page.
- 2. The system pops up an option pop-up window for the playlist. The playlist name is displayed at the top and provides "Edit" and "Delete Playlist" operations.

## Scenario 55

### Scenario Overview

The user creates or renames a playlist from the playlist list, and the system verifies the submitted name and refreshes the list.

### Scenario Steps

- 1. When creating a new playlist, the user clicks the New button in the upper right corner of the playlist page, and the system pops up a new playlist pop-up window with a name input box.
- 2. After the user clicks "Edit" in the playlist options pop-up window, the system pops up a rename pop-up window, and the name input box is pre-filled with the current playlist name.
- 3. The user enters or modifies the playlist name and clicks "OK".
- 4. When the name is empty or contains only blank spaces, the system prompts that the playlist name cannot be empty.
- 5. When the name exceeds 100 characters, the system prompts that the number of characters is too long.
- 6. If the name verification of the new playlist fails, the system will not create the playlist.
- 7. When the renamed name fails verification, the system retains the original name and keeps the rename pop-up window open.
- 8. After the name verification passes, the system creates a playlist or saves a new name, and instantly refreshes the list to display the new playlist or new name.

## Scenario 56

### Scenario Overview

The user deletes the existing playlist from the playlist option pop-up window.

### Scenario Steps

- 1. The user clicks "Delete Playlist" in the playlist's options pop-up window.
- 2. The system pops up a deletion confirmation prompt, displaying the name of the playlist to be deleted.
- 3. After the user confirms, the system will remove the playlist and refresh the list immediately. The deleted playlist will no longer be displayed in the list.

## Scenario 57

### Scenario Overview

Users can view the proportion of sound quality categories in the music library, the total size of the music library, and the number of files of each sound quality.

### Scenario Steps

- 1. The user enters the music library page. The system counts all valid songs in the music library and categorizes each song into Hi-Res, HQ, SQ or one of the other four categories.
- 2. The system calculates the proportion of each sound quality category based on the number of files, and displays the sectors in the order of Hi-Res, HQ, SQ, and others in a pie chart. Each sector is marked with the name and proportion of the category it belongs to.
- 3. Categories with zero quantity do not display sectors.
- 4. When there are no valid songs in the music library, the pie chart will not be displayed on the page.
- 5. The system summarizes the file sizes of all valid songs and displays the total size of the music library in an easy-to-read capacity format.
- 6. After the total size of the music library, the page displays the number of song files in HQ, SQ, Hi-Res, and other categories in order.

## Scenario 58

### Scenario Overview

The sound quality designation of the song list and the sound quality statistics of the music library use the same ranking rules.

### Scenario Steps

- 1. The sound quality is divided into four levels: NORMAL, HQ, SQ and Hi-Res. The system checks the audio format, sampling rate, bit depth and bit rate in the following order, and returns to the corresponding level if the condition is hit within the applicable branch.
- 2. When the audio format is DSF or DFF, it is determined to be Hi-Res.
- 3. When the sampling rate and bit depth of other formats can be obtained (neither is 0), if the sampling rate ≥ 44100 Hz and the bit depth ≥ 24 bit, it is determined to be Hi-Res.
- 4. When both the sampling rate and bit depth can be obtained and the Hi-Res condition is not met, FLAC files that meet the sampling rate ≥ 44100 Hz and bit depth ≥ 16 bit are determined to be SQ.
- 5. When both sampling rate and bit depth are available, the remaining FLAC files that do not meet the above conditions are determined to be HQ.
- 6. If the sampling rate or bit depth cannot be obtained, go to step 10 directly. For non-FLAC files that can obtain both sampling rate and bit depth and do not meet the Hi-Res condition, follow steps 7 to 9 to check the bit rate in sequence.
- 7. When the bit rate ≥ 800000 (800 kbps), it is determined as SQ.
- 8. When the bit rate is between 320000 (320 kbps) and 800000, it is determined as HQ.
- 9. The remaining situations are judged as normal.
- 10. When the sampling rate or bit depth cannot be obtained, follow the next four steps to check the bit rate.
- 11. When the bit rate is ≥ 1600000 (1600 kbps) and the audio format is not MP3, it is determined to be Hi-Res.
- 12. When the bit rate is between 800000 (800 kbps) and 1600000, it is determined as SQ.
- 13. When the bit rate is between 320000 (320 kbps) and 800000, it is determined as HQ.
- 14. The remaining situations are judged as normal.

## Scenario 59

### Scenario Overview

The system accumulates and saves the number of plays after the song reaches the duration threshold.

### Scenario Steps

- 1. Each time a song starts playing, the system checks whether the playback duration reaches the counting threshold (approximately 60 seconds or 90% of the song duration).
- 2. After reaching the threshold, the number of plays of the song is increased by one, and the system permanently saves the updated number.

## Scenario 60

### Scenario Overview

Users view the annual report entry and song play rankings on the statistics page.

### Scenario Steps

- 1. After the user enters the statistics page, the annual report entrance is displayed at the top of the page.
- 2. The system reads the songs with playback records, displays the ranking list below the annual report entrance from high to low, and displays the playback count on the right side of each song.
- 3. When there are no songs with playback records, the page displays an empty status prompt and does not display the ranking list.
- 4. In the Android implementation description, the annual report entry will only be displayed before a specific date, and the original requirement did not specify a date limit.

## Scenario 61

### Scenario Overview

The user returns to the corresponding list or main interface through the return button in the upper left corner of the page.

### Scenario Steps

- 1. Click Return on the album details page to close the details and return to the album list page.
- 2. Click Return on the artist details page to return to the artist list page.
- 3. Click Return on the playlist details page to return to the playlist list page.
- 4. Click Return on the music library page to close the music library page and return to the main interface before entering.
- 5. Click Return on the statistics page to close the statistics page and return to the main interface.
