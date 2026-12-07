import AVFoundation
import Foundation

struct OfflineTrack: Codable, Equatable, Sendable {
    let filename: String
    let title: String
    let bytes: Int64

    func url(in directory: URL) -> URL? {
        guard !filename.contains("/"), filename != ".", filename != "..", !filename.isEmpty else { return nil }
        return directory.appendingPathComponent(filename, isDirectory: false)
    }
}

actor OfflineMusicStore {
    enum Failure: String, LocalizedError {
        case changed = "offlineChanged"
        case invalid = "offlineInvalid"
        var errorDescription: String? { rawValue }
    }

    let directory: URL
    private var entries: [String: OfflineTrack]?
    init(directory: URL) { self.directory = directory }

    private var indexURL: URL { directory.appendingPathComponent("index.json") }

    func inventory() throws -> [String: OfflineTrack] {
        if let entries { return entries }
        do {
            let decoded = try JSONDecoder().decode([String: OfflineTrack].self, from: Data(contentsOf: indexURL))
            let present = decoded.filter { _, entry in
                guard let url = entry.url(in: directory),
                    let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
                else { return false }
                return attributes[.type] as? FileAttributeType == .typeRegular
                    && (attributes[.size] as? NSNumber)?.int64Value == entry.bytes
            }
            entries = present
            return present
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            entries = [:]
            return [:]
        }
    }

    func download(_ track: Track) throws -> OfflineTrack {
        try Task.checkCancellation()
        var updated = try inventory()
        if let existing = updated[track.id],
            let url = existing.url(in: directory), FileManager.default.isReadableFile(atPath: url.path)
        { return existing }

        let fm = FileManager.default
        let original = try fm.attributesOfItem(atPath: track.url.path)
        guard original[.type] as? FileAttributeType == .typeRegular,
            let size = (original[.size] as? NSNumber)?.int64Value, size > 0
        else { throw Failure.invalid }
        try fm.createDirectory(at: directory, withIntermediateDirectories: true)
        let name = UUID().uuidString + "." + track.url.pathExtension
        let staging = directory.appendingPathComponent("partial-" + name)
        let destination = directory.appendingPathComponent(name)
        var committed = false
        defer {
            try? fm.removeItem(at: staging)
            if !committed { try? fm.removeItem(at: destination) }
        }

        let source = try FileHandle(forReadingFrom: track.url)
        defer { try? source.close() }
        guard fm.createFile(atPath: staging.path, contents: nil) else { throw CocoaError(.fileWriteUnknown) }
        let output = try FileHandle(forWritingTo: staging)
        defer { try? output.close() }
        var written: Int64 = 0
        while written < size {
            try Task.checkCancellation()
            let amount = Int(min(size - written, 512 * 1024))
            guard let data = try source.read(upToCount: amount), !data.isEmpty else { throw Failure.changed }
            try output.write(contentsOf: data)
            written += Int64(data.count)
        }
        let current = try fm.attributesOfItem(atPath: track.url.path)
        guard (current[.size] as? NSNumber)?.int64Value == size,
            current[.modificationDate] as? Date == original[.modificationDate] as? Date,
            current[.systemFileNumber] as? NSNumber == original[.systemFileNumber] as? NSNumber
        else { throw Failure.changed }
        try output.synchronize()
        try output.close()
        try Task.checkCancellation()
        guard (try? AVAudioFile(forReading: staging).length).map({ $0 > 0 }) == true else { throw Failure.invalid }

        try fm.moveItem(at: staging, to: destination)
        let entry = OfflineTrack(filename: name, title: track.title, bytes: written)
        updated[track.id] = entry
        try save(updated)
        committed = true
        return entry
    }

    func remove(_ id: String) throws {
        var updated = try inventory()
        guard let entry = updated[id], let url = entry.url(in: directory) else { return }
        let fm = FileManager.default
        let staged = directory.appendingPathComponent("partial-remove-" + entry.filename)
        var moved = false
        do {
            try fm.moveItem(at: url, to: staged)
            moved = true
        } catch let error as CocoaError where error.code == .fileNoSuchFile || error.code == .fileReadNoSuchFile {}
        updated[id] = nil
        do { try save(updated) }
        catch {
            if moved { try? fm.moveItem(at: staged, to: url) }
            throw error
        }
        if moved { try? fm.removeItem(at: staged) }
    }

    func remap(_ paths: [String: String]) throws -> [String: OfflineTrack] {
        let previous = try inventory()
        var updated = previous
        for (key, entry) in previous {
            guard let newID = paths[key], newID != key, updated[newID] == nil else { continue }
            updated[key] = nil
            updated[newID] = entry
        }
        if updated != previous { try save(updated) }
        return updated
    }

    private func save(_ updated: [String: OfflineTrack]) throws {
        try JSONEncoder().encode(updated).write(to: indexURL, options: .atomic)
        entries = updated
    }
}
