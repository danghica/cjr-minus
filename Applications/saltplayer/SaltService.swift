import Foundation
import AppKit
import AVFoundation
import AudioToolbox
import CryptoKit

// Only platform services and library records live here. The emitted CJR
// controller owns the queue, selection and playback transitions.
struct Track: Codable {
    var id: Int
    var file: String
    var digest: String
    var title: String
    var artist: String
    var album: String
    var albumArtist: String
    var composer: String
    var number: Int
    var disc: Int
    var year: String
    var duration: Double
    var size: Int
    var format: String
    var artwork: String?
}
struct Playlist: Codable { var id: Int; var name: String; var tracks: [Int] }
struct Library: Codable {
    var version = 1
    var tracks: [Track] = []
    var playlists: [Playlist] = []
    var theme = "system"
    var nextID = 1
}

final class SaltService: NSObject, AVAudioPlayerDelegate {
    let root: URL
    var library = Library()
    var player: AVAudioPlayer?
    var generation = -1
    var ended = -1
    var queue: [Int] = []
    var position = -1
    var status = 0
    var page = 0
    var search = ""
    var scope = ""
    var context: [Int] = []
    var message = "Your music, a little closer. Import files or a folder to begin."
    var importLog: [String] = []
    var importing = false
    var importCount = 0
    var importTotal = 0
    var volume: Float = 0.75
    let fm = FileManager.default
    let formats: Set<String> = ["mp3", "aac", "m4a", "flac", "wav", "aiff", "aif"]

    init(root: URL) throws {
        self.root = root
        super.init()
        try fm.createDirectory(at: root.appendingPathComponent("Music"), withIntermediateDirectories: true)
        try fm.createDirectory(at: root.appendingPathComponent("Artwork"), withIntermediateDirectories: true)
        let database = root.appendingPathComponent("library.json")
        if fm.fileExists(atPath: database.path) {
            // Never overwrite a library that could not be decoded.
            library = try JSONDecoder().decode(Library.self, from: Data(contentsOf: database))
            guard library.version == 1 else { throw failure("Unsupported library version") }
        }
    }
    func failure(_ text: String) -> NSError { NSError(domain: "SaltPlayer", code: 1, userInfo: [NSLocalizedDescriptionKey: text]) }
    func save() throws {
        let data = try JSONEncoder().encode(library)
        try data.write(to: root.appendingPathComponent("library.json"), options: .atomic)
    }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        guard player === self.player else { return }
        ended = generation
        if !flag { message = "The audio file could not finish playing." }
    }
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        guard player === self.player else { return }
        ended = generation
        message = error?.localizedDescription ?? "Audio decoding failed."
    }
    func tracksForView() -> [Track] {
        var tracks = library.tracks
        if page == 1 && !scope.isEmpty { tracks = tracks.filter { $0.album == scope } }
        if page == 2 && !scope.isEmpty { tracks = tracks.filter { $0.artist == scope || $0.albumArtist == scope } }
        if page == 3, let id = Int(scope), let list = library.playlists.first(where: { $0.id == id }) {
            let lookup = Dictionary(uniqueKeysWithValues: tracks.map { ($0.id, $0) })
            tracks = list.tracks.compactMap { lookup[$0] }
        }
        if !search.isEmpty {
            tracks = tracks.filter { "\($0.title) \($0.artist) \($0.album)".localizedCaseInsensitiveContains(search) }
        }
        if page != 3 { tracks.sort { ($0.album, $0.disc, $0.number, $0.title) < ($1.album, $1.disc, $1.number, $1.title) } }
        return tracks
    }
    func snapshot() throws -> String {
        let tracks = tracksForView()
        context = tracks.map(\.id)
        let encoder = JSONEncoder()
        func jsonTracks(_ tracks: [Track]) throws -> [[String: Any]] {
            try tracks.map { track in
                var object = try JSONSerialization.jsonObject(with: encoder.encode(track)) as! [String: Any]
                if track.artwork != nil {
                    object["artworkURL"] = "/art/\(track.id)"
                }
                return object
            }
        }
        let trackJSON = try jsonTracks(tracks)
        let allJSON = try jsonTracks(library.tracks)
        let lists = try JSONSerialization.jsonObject(with: encoder.encode(library.playlists))
        let state: [String: Any] = ["tracks": trackJSON, "allTracks": allJSON, "playlists": lists,
            "theme": library.theme, "page": page, "scope": scope, "search": search,
            "queue": queue, "position": position, "status": status, "generation": generation,
            "elapsed": player?.currentTime ?? 0, "duration": player?.duration ?? 0,
            "volume": volume, "message": message, "importing": importing,
            "importCount": importCount, "importTotal": importTotal, "importLog": Array(importLog.suffix(200))]
        let data = try JSONSerialization.data(withJSONObject: state, options: [.sortedKeys])
        return context.map(String.init).joined(separator: ",") + "|" + library.tracks.map { String($0.id) }.joined(separator: ",") + "\t" + String(ended) + "\t" + String(decoding: data, as: UTF8.self)
    }
    func inspect(_ url: URL, id: Int, digest: String, size: Int) async throws -> Track {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        guard duration.isFinite && duration > 0 else { throw failure("No playable audio duration") }
        // Loading a player verifies the codec/container, rather than its suffix.
        let test = try AVAudioPlayer(contentsOf: url)
        guard test.prepareToPlay() else { throw failure("Unsupported audio encoding") }
        let metadata = (try? await asset.load(.metadata)) ?? []
        var values: [String: String] = [:]
        var artwork: Data?
        for item in metadata {
            let key = item.commonKey?.rawValue ?? (item.key as? String ?? "")
            if key.lowercased().contains("artwork"), let data = try? await item.load(.dataValue) { artwork = data }
            if let text = try? await item.load(.stringValue), !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                values[key.lowercased()] = text.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        // AudioToolbox exposes dictionary tags for containers whose common AV
        // metadata omits them (notably FLAC). Missing tags retain useful defaults.
        var audioFile: AudioFileID?
        if AudioFileOpenURL(url as CFURL, .readPermission, 0, &audioFile) == noErr, let audioFile {
            defer { AudioFileClose(audioFile) }
            var dictionary: Unmanaged<CFDictionary>?
            var bytes = UInt32(MemoryLayout<Unmanaged<CFDictionary>?>.size)
            if AudioFileGetProperty(audioFile, kAudioFilePropertyInfoDictionary, &bytes, &dictionary) == noErr,
               let dictionary = dictionary?.takeRetainedValue() as? [String: Any] {
                for (key, value) in dictionary where values[key.lowercased()] == nil { values[key.lowercased()] = String(describing: value) }
            }
        }
        func tag(_ keys: [String], _ fallback: String = "") -> String {
            keys.compactMap { values[$0] }.first(where: { !$0.isEmpty }) ?? fallback
        }
        var artworkPath: String?
        if artwork == nil {
            for name in ["cover.jpg", "folder.jpg", "cover.png", "folder.png"] {
                if let data = try? Data(contentsOf: url.deletingLastPathComponent().appendingPathComponent(name)), data.count < 10_000_000 {
                    artwork = data; break
                }
            }
        }
        if let artwork, artwork.count < 10_000_000, let image = NSImage(data: artwork) {
            let preview = NSImage(size: NSSize(width: 256, height: 256))
            preview.lockFocus()
            image.draw(in: NSRect(x: 0, y: 0, width: 256, height: 256))
            preview.unlockFocus()
            if let tiff = preview.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
           let png = rep.representation(using: .png, properties: [:]) {
            let path = "Artwork/\(id).png"
            try png.write(to: root.appendingPathComponent(path), options: .atomic)
            artworkPath = path
            }
        }
        return Track(id: id, file: "", digest: digest,
            title: tag(["title"], url.deletingPathExtension().lastPathComponent),
            artist: tag(["artist"], "Unknown Artist"),
            album: tag(["albumname", "album"], url.deletingLastPathComponent().lastPathComponent),
            albumArtist: tag(["albumartist", "album artist"]), composer: tag(["composer"]),
            number: Int(tag(["tracknumber", "track number"]).split(separator: "/").first ?? "0") ?? 0,
            disc: Int(tag(["discnumber", "disc number"]).split(separator: "/").first ?? "0") ?? 0,
            year: tag(["creationdate", "year", "date"]), duration: duration, size: size,
            format: url.pathExtension.uppercased(), artwork: artworkPath)
    }
    func importFiles(_ urls: [URL]) -> [URL] {
        var files: [URL] = []
        for url in urls {
            var directory: ObjCBool = false
            if fm.fileExists(atPath: url.path, isDirectory: &directory), directory.boolValue {
                if let enumerator = fm.enumerator(at: url, includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
                    for case let file as URL in enumerator {
                        let resource = try? file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
                        if resource?.isRegularFile == true && resource?.isSymbolicLink != true { files.append(file) }
                    }
                }
            } else { files.append(url) }
        }
        return files
    }
    func beginImport(_ urls: [URL]) {
        guard !importing else { message = "An import is already in progress."; return }
        importing = true; importCount = 0; importTotal = 0; importLog = []
        Task { @MainActor in
            defer { importing = false }
            let files = importFiles(urls)
            importTotal = files.count
            for url in files {
                defer { importCount += 1 }
                do {
                    guard formats.contains(url.pathExtension.lowercased()) else { throw failure("Unsupported format") }
                    let data = try Data(contentsOf: url, options: .mappedIfSafe)
                    guard data.count >= 1024 else { throw failure("File is smaller than 1 KB") }
                    let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
                    guard !library.tracks.contains(where: { $0.digest == digest }) else { throw failure("Already imported") }
                    let id = library.nextID
                    guard id < 1_000_000 else { throw failure("Library limit reached") }
                    var track = try await inspect(url, id: id, digest: digest, size: data.count)
                    let path = "Music/\(id).\(url.pathExtension.lowercased())"
                    let destination = root.appendingPathComponent(path)
                    // A prior interrupted import may have left an unreferenced file.
                    if fm.fileExists(atPath: destination.path) { try fm.removeItem(at: destination) }
                    try data.write(to: destination, options: .atomic)
                    track.file = path
                    let previous = library
                    library.tracks.append(track); library.nextID += 1
                    do { try save() } catch { library = previous; try? fm.removeItem(at: destination); throw error }
                    importLog.append("Imported \(track.title)")
                } catch { importLog.append("\(url.lastPathComponent): \(error.localizedDescription)") }
                await Task.yield()
            }
            message = "Import complete. \(library.tracks.count) songs in your library."
        }
    }
    func viewAction(_ data: [String: Any]) throws {
        switch data["op"] as? String ?? "" {
        case "browse": scope = data["scope"] as? String ?? ""; search = ""
        case "search": search = String((data["query"] as? String ?? "").prefix(500))
        case "import":
            guard !importing else { return }
            let panel = NSOpenPanel()
            panel.canChooseFiles = true; panel.canChooseDirectories = true
            panel.allowsMultipleSelection = true; panel.message = "Copy music into SaltPlayer"
            NSApp.activate(ignoringOtherApps: true)
            panel.begin { result in if result == .OK { self.beginImport(panel.urls) } }
        case "theme":
            let theme = data["theme"] as? String ?? "system"
            guard ["light", "dark", "system"].contains(theme) else { throw failure("Invalid theme") }
            library.theme = theme; try save()
        case "createPlaylist", "renamePlaylist":
            let name = (data["name"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty && name.count <= 100 else { throw failure("Use a playlist name of 1–100 characters") }
            if data["op"] as? String == "createPlaylist" {
                guard library.nextID < 1_000_000 else { throw failure("Library limit reached") }
                library.playlists.append(Playlist(id: library.nextID, name: name, tracks: [])); library.nextID += 1
            } else if let id = data["id"] as? Int, let index = library.playlists.firstIndex(where: { $0.id == id }) { library.playlists[index].name = name }
            try save()
        case "deletePlaylist":
            let id = data["id"] as? Int ?? -1
            library.playlists.removeAll { $0.id == id }; if scope == String(id) { scope = "" }; try save()
        case "addToPlaylist", "removeFromPlaylist":
            guard let id = data["id"] as? Int, let i = library.playlists.firstIndex(where: { $0.id == id }) else { throw failure("Playlist not found") }
            let ids = (data["tracks"] as? [Int] ?? []).filter { id in library.tracks.contains { $0.id == id } }
            if data["op"] as? String == "addToPlaylist" {
                for id in ids where !library.playlists[i].tracks.contains(id) { library.playlists[i].tracks.append(id) }
            } else { library.playlists[i].tracks.removeAll { ids.contains($0) } }
            try save()
        default: break
        }
    }
    func handle(_ line: String) async -> String {
        let parts = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
        do {
            switch parts.first ?? "" {
            case "import":
                // Local pipe-only test/import API. Browser JSON cannot select it.
                let paths = try JSONSerialization.jsonObject(with: Data(parts[1].utf8)) as? [String] ?? []
                beginImport(paths.map { URL(fileURLWithPath: $0) })
            case "view":
                page = min(4, max(0, Int(parts.count > 1 ? parts[1] : "0") ?? 0))
                if parts.count > 2, let bytes = parts[2].data(using: .utf8), let data = try JSONSerialization.jsonObject(with: bytes) as? [String: Any] { try viewAction(data) }
            case "publish":
                status = Int(parts[1]) ?? 0; position = Int(parts[2]) ?? -1
                queue = parts.count > 4 ? parts[4].split(separator: ",").compactMap { Int($0) } : []
            case "play":
                guard let id = Int(parts[1]), let track = library.tracks.first(where: { $0.id == id }) else { throw failure("Track not found") }
                player?.stop(); player = nil; ended = -1
                generation = Int(parts[2]) ?? -1
                let audio = try AVAudioPlayer(contentsOf: root.appendingPathComponent(track.file))
                audio.delegate = self; audio.volume = volume
                guard audio.play() else { throw failure("Playback could not start") }
                player = audio
            case "pause": player?.pause()
            case "resume": guard player?.play() == true else { throw failure("Playback could not resume") }
            case "stop": player?.stop(); player = nil; ended = -1
            case "seek": player?.currentTime = max(0, min(player?.duration ?? 0, Double(parts[1]) ?? 0)); ended = -1
            case "volume": volume = Float(max(0, min(100, Int(parts[1]) ?? 75))) / 100; player?.volume = volume
            case "quit": player?.stop(); exit(0)
            default: break
            }
            return try snapshot()
        } catch {
            message = error.localizedDescription
            return "!\t-1\t" + ((try? snapshot().split(separator: "\t", maxSplits: 2).last.map(String.init)) ?? "{}")
        }
    }
}

if CommandLine.arguments.contains("--probe") {
    for path in CommandLine.arguments.dropFirst(2) {
        do {
            let audio = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            let ready = audio.prepareToPlay(); let playing = audio.play()
            audio.pause(); audio.currentTime = min(0.1, audio.duration / 2); audio.volume = 0.2; audio.stop()
            print("\(URL(fileURLWithPath: path).lastPathComponent): ready=\(ready) play=\(playing) duration=\(audio.duration)")
            if !ready || !playing { exit(1) }
        } catch { fputs("\(path): \(error)\n", stderr); exit(1) }
    }
} else {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let root = ProcessInfo.processInfo.environment["SALTPLAYER_HOME"].map { URL(fileURLWithPath: $0) }
        ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Music/SaltPlayer")
    do {
        let service = try SaltService(root: root)
        DispatchQueue.global().async {
            while let line = readLine() {
                let done = DispatchSemaphore(value: 0)
                Task { @MainActor in
                    let response = await service.handle(line)
                    print(response); fflush(stdout); done.signal()
                }
                done.wait()
            }
            exit(0)
        }
        app.run()
    } catch { fputs("SaltPlayer library: \(error.localizedDescription)\n", stderr); exit(1) }
}
