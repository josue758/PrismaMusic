import AVFoundation
import XCTest

@testable import PrismaMusic

final class ListeningTests: XCTestCase {
    @MainActor
    func testOfflineCopySurvivesMissingOriginalAndKeepsOriginalTrackIdentity() async throws {
        actor Opens {
            var urls: [URL] = []
            func record(_ url: URL) { urls.append(url) }
        }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let sample = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/PrismaMusic/Resources/Demo/01-Orbita.m4a")
        let source = directory.appendingPathComponent("nas-copy.m4a")
        try FileManager.default.copyItem(at: sample, to: source)
        let track = Track(
            url: source, title: "Pista del NAS", artist: "Prisma", album: "Pruebas", genre: "", year: "",
            duration: 24, favorite: true, sourceIsNetwork: true)
        let state = directory.appendingPathComponent("State")
        let store = LibraryStore(directory: state, autoStart: false)
        store.tracks = [track]
        store.save()
        await store.downloadOffline([track, track])
        XCTAssertEqual(store.offlineDone, 1)
        let cached = store.playbackTrack(track).url
        XCTAssertNotEqual(cached, source)
        XCTAssertEqual(try Data(contentsOf: cached), try Data(contentsOf: sample))
        try await store.flushSaving()
        try FileManager.default.removeItem(at: source)

        let opens = Opens()
        let reopened = LibraryStore(directory: state, autoStart: false, openAudioFile: { url in
            await opens.record(url)
            throw CocoaError(.fileReadUnknown)
        })
        await reopened.loadOfflineMusic()
        reopened.navigateTo("offlineLibrary")
        XCTAssertEqual(reopened.filtered.map(\.id), [track.id])
        reopened.play(track)
        await reopened.waitForPlaybackLoad()
        let opened = await opens.urls
        XCTAssertEqual(opened, [cached])
        await reopened.removeOffline(track.id)
        XCTAssertTrue(reopened.filtered.isEmpty)
        XCTAssertEqual(reopened.track(for: track.id), track)
        XCTAssertFalse(FileManager.default.fileExists(atPath: cached.path))
    }

    @MainActor
    func testSavedListeningSessionRestoresPausedQueueAndPosition() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let tracks = ["Primera", "Segunda", "Tercera"].map { name in
            Track(url: directory.appendingPathComponent("\(name).m4a"), title: name, artist: "", album: "",
                  genre: "", year: "", duration: 90)
        }
        let store = LibraryStore(directory: directory, autoStart: false)
        store.tracks = tracks
        store.save()
        XCTAssertFalse(store.saveListeningSession("Sin cola"))
        store.currentID = tracks[1].id
        store.position = 22
        store.shuffle = true
        store.repeatMode = 1
        store.queue = [tracks[0].id, tracks[1].id, tracks[2].id]
        XCTAssertTrue(store.saveListeningSession("  Discos nocturnos "))
        let saved = try XCTUnwrap(store.savedListeningSessions.first)
        XCTAssertEqual(saved.name, "Discos nocturnos")
        try await store.flushSaving()

        let reopened = LibraryStore(directory: directory, autoStart: false, openAudioFile: { _ in
            XCTFail("Loading a paused session must not open the audio")
            throw CocoaError(.fileReadUnknown)
        })
        XCTAssertEqual(reopened.savedListeningSessions, [saved])
        reopened.currentID = tracks[2].id
        reopened.queue = [tracks[2].id]
        reopened.isPlaying = true
        let loaded = await reopened.loadListeningSession(saved.id)
        XCTAssertTrue(loaded)
        XCTAssertFalse(reopened.isPlaying)
        XCTAssertEqual(reopened.queue, tracks.map(\.id))
        XCTAssertEqual(reopened.currentID, tracks[1].id)
        XCTAssertEqual(reopened.position, 22)
        XCTAssertTrue(reopened.shuffle)
        XCTAssertEqual(reopened.repeatMode, 1)

        reopened.tracks.removeAll { $0.id == tracks[1].id }
        let partial = await reopened.loadListeningSession(saved.id)
        XCTAssertTrue(partial)
        XCTAssertEqual(reopened.queue, [tracks[0].id, tracks[2].id])
        XCTAssertEqual(reopened.currentID, tracks[0].id)
        XCTAssertEqual(reopened.position, 0)
        XCTAssertTrue(reopened.renameListeningSession(saved.id, name: "Otra noche"))
        XCTAssertEqual(reopened.savedListeningSessions.first?.name, "Otra noche")
        reopened.removeListeningSession(saved.id)
        try await reopened.flushSaving()
        XCTAssertTrue(LibraryStore(directory: directory, autoStart: false).savedListeningSessions.isEmpty)
    }

    @MainActor
    func testRefreshingAudioDetailsUpdatesOnlySelectedTechnicalFields() async throws {
        let state = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: state, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: state) }
        let sample = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/PrismaMusic/Resources/Demo/01-Orbita.m4a")
        let url = state.appendingPathComponent("edited.m4a")
        try FileManager.default.copyItem(at: sample, to: url)
        let selected = Track(
            url: url, title: "Título corregido", artist: "Artista corregido", album: "Álbum corregido",
            genre: "Jazz", year: "2000", duration: 123, lyrics: "Letra guardada", favorite: true, playCount: 8)
        var untouched = selected
        untouched.url = state.appendingPathComponent("other.m4a")
        let store = LibraryStore(directory: state, autoStart: false)
        store.tracks = [selected, untouched]
        let result = await store.refreshAudioDetails(ids: [selected.id]) { _, _ in }
        XCTAssertEqual(result?.succeeded, 1)
        XCTAssertNil(store.scanAudit)
        let reopened = LibraryStore(directory: state, autoStart: false)
        let refreshed = try XCTUnwrap(reopened.track(for: selected.id))
        XCTAssertEqual(refreshed.codecLabel, "AAC")
        XCTAssertEqual(refreshed.sampleRate, 22_050)
        XCTAssertEqual(refreshed.channels, 1)
        XCTAssertEqual(refreshed.title, selected.title)
        XCTAssertEqual(refreshed.album, selected.album)
        XCTAssertEqual(refreshed.lyrics, selected.lyrics)
        XCTAssertEqual(refreshed.duration, selected.duration)
        XCTAssertTrue(refreshed.favorite)
        XCTAssertEqual(refreshed.playCount, selected.playCount)
        XCTAssertEqual(reopened.track(for: untouched.id), untouched)
        XCTAssertEqual(try Data(contentsOf: url), try Data(contentsOf: sample))
    }

    func testAudioVerificationDecodesSupportedAudioAndReportsMissingAndInvalidFiles() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let sample = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/PrismaMusic/Resources/Demo/01-Orbita.m4a")
        let valid = directory.appendingPathComponent("valid.m4a")
        let invalid = directory.appendingPathComponent("invalid.m4a")
        let missing = directory.appendingPathComponent("missing.m4a")
        try FileManager.default.copyItem(at: sample, to: valid)
        let corrupted = Data("invalid audio".utf8)
        try corrupted.write(to: invalid)
        let tracks = [valid, invalid, missing].map {
            Track(url: $0, title: $0.lastPathComponent, artist: "", album: "", genre: "", year: "", duration: 0)
        }

        for mode in AudioVerificationMode.allCases {
            let report = await AudioFileVerification.run(tracks, mode: mode)
            XCTAssertEqual(report.checked, 3)
            XCTAssertEqual(report.succeeded, 1)
            XCTAssertEqual(report.failed, 2)
            XCTAssertEqual(report.issues.map(\.url), [invalid, missing])
            XCTAssertEqual(report.issues.last?.reason, .inaccessible)
        }
        XCTAssertEqual(try Data(contentsOf: invalid), corrupted)
        XCTAssertFalse(FileManager.default.fileExists(atPath: missing.path))

        let cancelled = await Task.detached {
            await AudioFileVerification.run(tracks, mode: .complete) { _, _ in
                withUnsafeCurrentTask { $0?.cancel() }
            }
        }.value
        XCTAssertTrue(cancelled.cancelled)
        XCTAssertEqual(cancelled.checked, 0)
    }

    func testListeningMixesRankAlternateArtistsAndRediscoverExistingTracks() {
        let now = Date(timeIntervalSince1970: 1_800_055_000)
        func track(_ title: String, _ artist: String, playedDaysAgo: Int? = nil) -> Track {
            Track(
                url: URL(fileURLWithPath: "/Music/\(title).flac"), title: title, artist: artist, album: "Cielo",
                genre: "Ambient", year: "2026", duration: 60,
                lastPlayed: playedDaysAgo.map { now.addingTimeInterval(-Double($0) * 86_400) })
        }
        let first = track("Órbita", "Mar", playedDaysAgo: 1)
        let sameArtist = track("Sol", "Már", playedDaysAgo: 1)
        let second = track("Círculo", "Rio", playedDaysAgo: 1)
        let oldest = track("Bruma", "Nube", playedDaysAgo: 70)
        var favorite = track("Noche", "Nube", playedDaysAgo: 35)
        favorite.favorite = true
        let unplayed = track("Eco", "Nube")
        var hidden = track("Copia", "Rio")
        hidden.hiddenDuplicate = true
        let removed = track("Anterior", "Valle")
        let library = [unplayed, first, hidden, sameArtist, favorite, second, oldest]
        let events = [first, hidden, removed, sameArtist, first, sameArtist, first, second].map {
            ListeningEvent(track: $0, at: now)
        }
        XCTAssertEqual(ListeningMix.mostPlayed.tracks(from: library, events: events, limit: 2).map(\.id),
                       [first.id, sameArtist.id])
        XCTAssertEqual(ListeningMix.varied.tracks(from: library, events: events, limit: 10).map(\.id),
                       [first.id, second.id, sameArtist.id])
        XCTAssertEqual(ListeningMix.rediscover.tracks(from: library, events: [], limit: 25, now: now).map(\.id),
                       [favorite.id, oldest.id])
        XCTAssertEqual(
            ListeningMix.rediscover.tracks(from: library, events: [], limit: 25, search: "bruma cielo", now: now).map(\.id),
            [oldest.id])
        XCTAssertTrue(ListeningMix.mostPlayed.tracks(from: library, events: [], limit: 10).isEmpty)
    }

    @MainActor
    func testListeningHistoryReportsRepeatedStartsAndCanBeDisabledAndCleared() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = LibraryStore(directory: directory, autoStart: false)
        let now = Date(timeIntervalSince1970: 1_800_055_000)
        let song = Track(
            url: directory.appendingPathComponent("one.flac"), title: "Órbita", artist: "Prisma", album: "Cielo",
            genre: "Ambient", year: "2026", duration: 60, playCount: 4)
        var other = song
        other.url = directory.appendingPathComponent("two.flac")
        other.title = "Tarde"
        other.artist = "Mar"
        store.tracks = [song, other]
        store.save()
        store.recordListeningStart(other, at: now.addingTimeInterval(-9 * 86_400))
        store.recordListeningStart(song, at: now.addingTimeInterval(-86_400))
        store.recordListeningStart(song, at: now)
        store.recordListeningStart(other, at: now)
        store.preferences.recordListeningHistory = false
        store.recordListeningStart(other, at: now)
        try await store.flushSaving()

        let reopened = LibraryStore(directory: directory, autoStart: false)
        XCTAssertFalse(reopened.preferences.recordListeningHistory)
        XCTAssertEqual(reopened.listeningHistory.count, 4)
        let week = ListeningHistoryReport(events: reopened.listeningHistory, now: now)
        XCTAssertEqual(week.events.map(\.trackID), [other.id, song.id, song.id])
        XCTAssertEqual(week.days.map(\.count), [0, 0, 0, 0, 0, 1, 2])
        XCTAssertEqual(week.uniqueTracks, 2)
        XCTAssertEqual(week.topTracks.first?.count, 2)
        XCTAssertEqual(week.topArtists.first?.title, "Prisma")
        let month = ListeningHistoryReport(events: reopened.listeningHistory, search: "orbita cielo", days: 30, now: now)
        XCTAssertEqual(month.events.map(\.trackID), [song.id, song.id])
        XCTAssertEqual(ListeningHistoryReport(events: reopened.listeningHistory, days: 30, now: now).events.count, 4)

        reopened.clearListeningHistory()
        try await reopened.flushSaving()
        let cleared = LibraryStore(directory: directory, autoStart: false)
        XCTAssertTrue(cleared.listeningHistory.isEmpty)
        XCTAssertEqual(cleared.track(for: song.id)?.playCount, 4)
    }
    func testHeadroomAndPresetValidation() throws {
        var p = ListeningPreferences()
        p.eqEnabled = true
        p.selectPreset("electronic")
        p.preamp = -2
        XCTAssertEqual(p.effectivePreamp, -7)
        p.autoHeadroom = false
        XCTAssertEqual(p.effectivePreamp, -2)
        p.eqEnabled = false
        XCTAssertEqual(p.effectivePreamp, 0)
        p.eqGains = [Float.nan]
        p.playbackRate = 99
        p.balance = -3
        p.sanitize()
        XCTAssertEqual(p.eqGains.count, 10)
        XCTAssertEqual(p.playbackRate, 1.5)
        XCTAssertEqual(p.balance, -1)
        XCTAssertEqual(try JSONDecoder().decode(ListeningPreferences.self, from: JSONEncoder().encode(p)), p)
    }
    @MainActor
    func testPlaylistsQueueAndPreferencesPersist() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = LibraryStore(directory: directory, autoStart: false)
        let a = Track(
            url: URL(fileURLWithPath: "/a.flac"), title: "A", artist: "Artist", album: "Album", genre: "Jazz",
            year: "2026", duration: 12, format: "FLAC")
        let b = Track(
            url: URL(fileURLWithPath: "/b.mp3"), title: "B", artist: "Artist", album: "Album", genre: "Rock",
            year: "2026", duration: 14, format: "MP3")
        store.tracks = [a, b]
        store.createPlaylist("Noches")
        let playlist = store.playlists[0]
        store.add(a, to: playlist)
        store.add(a, to: playlist)
        store.add(b, to: playlist)
        XCTAssertEqual(store.playlists[0].trackIDs.count, 2)
        store.section = "playlist:\(playlist.id)"
        XCTAssertEqual(store.filtered.map(\.id), [a.id, b.id])
        store.removeFromPlaylist(a)
        XCTAssertEqual(store.filtered.map(\.id), [b.id])
        store.preferences.eqEnabled = true
        store.preferences.selectPreset("jazz")
        store.preferences.lyricsOffset = 1.2
        try await store.flushSaving()
        let restored = LibraryStore(directory: directory, autoStart: false)
        XCTAssertEqual(restored.preferences.eqGains, ListeningPreferences.presets["jazz"])
        XCTAssertEqual(restored.preferences.lyricsOffset, 1.2)
        XCTAssertEqual(restored.playlists[0].trackIDs, [b.id])
        store.currentID = a.id
        store.queue = [a.id, b.id]
        store.enqueue(b, next: true)
        XCTAssertEqual(store.queue, [a.id, b.id])
        store.removeQueued(a)
        XCTAssertEqual(store.queue.count, 2)
        store.moveQueued(b, direction: -1)
        XCTAssertEqual(store.queue, [b.id, a.id])
        store.shuffle = true
        XCTAssertEqual(store.queue.first, a.id)
        XCTAssertEqual(Set(store.queue), Set([a.id, b.id]))
        store.shuffle = false
        store.section = "lossless"
        XCTAssertEqual(store.filtered.map(\.id), [a.id])
        store.setSleepTimer(minutes: 15)
        XCTAssertNotNil(store.sleepDeadline)
        XCTAssertEqual(store.sleepRemaining, 900)
        store.setSleepTimer(minutes: nil)
        XCTAssertNil(store.sleepDeadline)
    }

    @MainActor
    func testSleepTimerModeChangesAndExpirationPreservesQueue() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = LibraryStore(directory: directory, autoStart: false)
        store.setSleepTimer(minutes: 240)
        XCTAssertEqual(store.sleepRemaining, 14_400)
        store.setSleepTimer(minutes: 241)
        XCTAssertEqual(store.sleepRemaining, 14_400)
        store.stopAfterCurrent = true
        XCTAssertNil(store.sleepDeadline)
        XCTAssertEqual(store.sleepRemaining, 0)
        store.setSleepTimer(minutes: 1)
        XCTAssertFalse(store.stopAfterCurrent)
        let expiry = try XCTUnwrap(store.sleepDeadline)
        store.queue = ["/Music/track.flac"]
        store.isPlaying = true
        store.checkSleepTimer(at: expiry.addingTimeInterval(-5))
        XCTAssertTrue(store.isPlaying)
        XCTAssertEqual(store.sleepRemaining, 5)
        store.checkSleepTimer(at: expiry)
        XCTAssertFalse(store.isPlaying)
        XCTAssertFalse(store.sleepTimerActive)
        XCTAssertEqual(store.sleepRemaining, 0)
        XCTAssertEqual(store.queue, ["/Music/track.flac"])
        store.stopAfterCurrent = true
        store.cancelSleepTimer()
        XCTAssertFalse(store.sleepTimerActive)
    }
    @MainActor
    func testVersionOneLibraryMigratesWithoutLosingTags() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var original = Track(
            url: URL(fileURLWithPath: "/old.m4a"), title: "Título editado", artist: "Artista", album: "Álbum",
            genre: "Jazz", year: "1997", duration: 123)
        original.favorite = true
        var object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(original)) as! [String: Any]
        object.removeValue(forKey: "playCount")
        object.removeValue(forKey: "lastPlayed")
        let old: [String: Any] = ["tracks": [object], "sources": [], "edited": [original.id]]
        try JSONSerialization.data(withJSONObject: old).write(to: directory.appendingPathComponent("library.json"))
        let store = LibraryStore(directory: directory, autoStart: false)
        XCTAssertEqual(store.tracks.count, 1)
        XCTAssertEqual(store.tracks[0].title, original.title)
        XCTAssertTrue(store.tracks[0].favorite)
        XCTAssertTrue(store.playlists.isEmpty)
        store.createPlaylist("Nueva")
        try await store.flushSaving()
        let restored = LibraryStore(directory: directory, autoStart: false)
        XCTAssertEqual(restored.tracks[0].genre, "Jazz")
        XCTAssertEqual(restored.playlists[0].name, "Nueva")
    }
    @MainActor
    func testCompressedDemoPlaybackSeekAndStereoBalance() throws {
        let demo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Sources/PrismaMusic/Resources/Demo/01-Orbita.m4a")
        let audio = try AudioPlayback(contentsOf: demo)
        let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)!
        try audio.engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 1024)
        var prefs = ListeningPreferences()
        prefs.balance = 1
        prefs.playbackRate = 1.25
        prefs.eqEnabled = true
        prefs.selectPreset("jazz")
        audio.apply(prefs)
        XCTAssertTrue(audio.play())
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 1024)!
        var left = 0.0
        var right = 0.0
        for iteration in 0..<80 {
            if try audio.engine.renderOffline(1024, to: buffer) == .success && iteration > 20 {
                for i in 0..<Int(buffer.frameLength) {
                    left += pow(Double(buffer.floatChannelData![0][i]), 2)
                    right += pow(Double(buffer.floatChannelData![1][i]), 2)
                }
            }
        }
        XCTAssertGreaterThan(right, 0.01)
        XCTAssertGreaterThan(right, left * 2, "Stereo balance must affect the actual audio output")
        XCTAssertGreaterThan(audio.currentTime, 0)
        audio.currentTime = 5
        XCTAssertEqual(audio.currentTime, 5, accuracy: 0.1)
        audio.pause()
        XCTAssertFalse(audio.isPlaying)
        XCTAssertTrue(audio.play())
        audio.stop()
        XCTAssertEqual(audio.currentTime, 0)
    }
    @MainActor
    func testRealEqualizerRendersAndAttenuatesOneKilohertz() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".wav")
        defer { try? FileManager.default.removeItem(at: url) }
        let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)!
        do {
            let file = try AVAudioFile(forWriting: url, settings: format.settings)
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 96000)!
            buffer.frameLength = 96000
            for channel in 0..<2 {
                for i in 0..<96000 {
                    buffer.floatChannelData![channel][i] = sin(Float(i) * 2 * .pi * 1000 / 48000) * 0.1
                }
            }
            try file.write(from: buffer)
        }
        func render(attenuated: Bool) throws -> Double {
            let player = try AudioPlayback(contentsOf: url)
            try player.engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 1024)
            var prefs = ListeningPreferences()
            prefs.eqEnabled = attenuated
            prefs.eqGains[5] = -12
            player.apply(prefs)
            XCTAssertEqual(player.equalizer.bands[5].gain, -12)
            XCTAssertTrue(player.play())
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 1024)!
            var sum = 0.0
            var count = 0
            for iteration in 0..<60 {
                let status = try player.engine.renderOffline(1024, to: buffer)
                if status == .success && iteration > 12 {
                    for i in 0..<Int(buffer.frameLength) {
                        let x = Double(buffer.floatChannelData![0][i])
                        sum += x * x
                        count += 1
                    }
                }
            }
            XCTAssertGreaterThan(count, 1000)
            player.pause()
            XCTAssertFalse(player.isPlaying)
            player.currentTime = 0.5
            XCTAssertEqual(player.currentTime, 0.5, accuracy: 0.001)
            return sqrt(sum / Double(max(1, count)))
        }
        let flat = try render(attenuated: false)
        let eq = try render(attenuated: true)
        XCTAssertGreaterThan(flat, 0.01)
        XCTAssertLessThan(eq, flat * 0.5, "The actual processed audio must change, not just the sliders")
    }
    @MainActor
    func testMountedNASStreamsAndSeeksWhenRequested() async throws {
        guard let path = ProcessInfo.processInfo.environment["PRISMA_NAS_FILE"] else {
            throw XCTSkip("Opt-in mounted NAS streaming check")
        }
        let url = URL(fileURLWithPath: path)
        let track = try await MetadataReader.read(url)
        XCTAssertEqual(track.sourceIsNetwork, true)
        XCTAssertGreaterThan(track.duration, 10)
        XCTAssertGreaterThan(track.fileSize ?? 0, 1000)
        XCTAssertGreaterThan(track.bitrate ?? 0, 0)
        let openedAt = Date()
        let opened = try await AudioFileLoader.shared.open(url)
        XCTAssertFalse(opened.openedOnMainThread)
        let openSeconds = Date().timeIntervalSince(openedAt)
        let player = try AudioPlayback(file: opened.file)
        let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)!
        try player.engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 1024)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 1024)!
        func renderEnergy() throws -> Double {
            var energy = 0.0
            for _ in 0..<60 {
                if try player.engine.renderOffline(1024, to: buffer) == .success {
                    for channel in 0..<2 {
                        for index in 0..<Int(buffer.frameLength) {
                            energy += pow(Double(buffer.floatChannelData![channel][index]), 2)
                        }
                    }
                }
            }
            return energy
        }
        XCTAssertTrue(player.play())
        XCTAssertGreaterThan(try renderEnergy(), 0.01, "Actual audio must decode from the network file")
        let library = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: library) }
        let store = LibraryStore(directory: library, autoStart: false)
        store.sources = [MusicSource(url: url)]
        let scan = Task { await store.scanNewMusic() }
        for _ in 0..<100 {
            if store.scanning || !store.tracks.isEmpty { break }
            try await Task.sleep(for: .milliseconds(1))
        }
        XCTAssertTrue(store.scanning)
        XCTAssertTrue(player.isPlaying)
        XCTAssertGreaterThan(try renderEnergy(), 0.01, "Network audio must still decode during an incremental scan")
        await scan.value
        XCTAssertEqual(store.tracks.map(\.url), [url])
        try await store.flushSaving()
        let target = min(30, track.duration / 2)
        player.currentTime = target
        XCTAssertEqual(player.currentTime, target, accuracy: 0.1)
        XCTAssertGreaterThan(try renderEnergy(), 0.01, "Audio must also decode after a seek")
        player.pause()
        XCTAssertFalse(player.isPlaying)
        XCTAssertTrue(player.play())
        XCTAssertGreaterThan(try renderEnergy(), 0.01)
        player.stop()
        print(
            "PRISMA_NAS format=\(track.format ?? "?") rate=\(track.sampleRate ?? 0) bits=\(track.bitDepth ?? 0) bitrate=\(track.bitrate ?? 0) decoded-and-seeked=true incremental-scan=true background-open-seconds=\(openSeconds)"
        )
    }

}
