import AVFoundation
import Foundation

enum AudioVerificationMode: String, CaseIterable, Sendable {
    case quick = "verifyQuick"
    case complete = "verifyComplete"
}

struct AudioVerificationReport: Sendable {
    struct Issue: Identifiable, Sendable {
        var id: String { url.path }
        let url: URL
        let title: String
        let reason: Reason
        let details: String?
    }

    enum Reason: String, Error, Sendable {
        case inaccessible = "verifyInaccessible"
        case invalidAudio = "verifyInvalidAudio"
        case decoderError = "verifyDecoderError"
    }

    static let issueLimit = 500
    let total: Int
    var checked = 0
    var succeeded = 0
    var failed: Int { checked - succeeded }
    var issues: [Issue] = []
    var cancelled = false
}

enum AudioFileVerification {
    static func run(
        _ tracks: [Track], mode: AudioVerificationMode,
        progress: @Sendable (AudioVerificationReport, String) async -> Void = { _, _ in }
    ) async -> AudioVerificationReport {
        var report = AudioVerificationReport(total: tracks.count)
        var lastUpdate: ContinuousClock.Instant?
        for track in tracks {
            if Task.isCancelled { break }
            let now = ContinuousClock.now
            if lastUpdate.map({ $0.duration(to: now) >= .milliseconds(180) }) ?? true {
                await progress(report, track.title)
                lastUpdate = now
            }
            do {
                try verify(track.url, mode: mode)
                report.succeeded += 1
            } catch is CancellationError {
                break
            } catch {
                if Task.isCancelled { break }
                if report.issues.count < AudioVerificationReport.issueLimit {
                    let reason = error as? AudioVerificationReport.Reason
                    report.issues.append(.init(
                        url: track.url, title: track.title, reason: reason ?? .decoderError,
                        details: reason == nil ? error.localizedDescription : nil))
                }
            }
            report.checked += 1
        }
        report.cancelled = Task.isCancelled && report.checked < report.total
        return report
    }

    private static func verify(_ url: URL, mode: AudioVerificationMode) throws {
        try Task.checkCancellation()
        let file: AVAudioFile
        do {
            file = try AVAudioFile(forReading: url)
        } catch {
            try Task.checkCancellation()
            if !FileManager.default.isReadableFile(atPath: url.path) {
                throw AudioVerificationReport.Reason.inaccessible
            }
            throw error
        }
        try Task.checkCancellation()
        let length = file.length
        let capacity: AVAudioFrameCount = 8_192
        guard length > 0, file.processingFormat.channelCount > 0, file.processingFormat.channelCount <= 64,
            let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: capacity)
        else { throw AudioVerificationReport.Reason.invalidAudio }

        func read() throws {
            try Task.checkCancellation()
            let position = file.framePosition
            let frames = AVAudioFrameCount(min(length - position, AVAudioFramePosition(capacity)))
            buffer.frameLength = 0
            try file.read(into: buffer, frameCount: frames)
            guard buffer.frameLength > 0, file.framePosition > position else {
                throw AudioVerificationReport.Reason.invalidAudio
            }
        }

        try read()
        if mode == .quick {
            if file.framePosition < length {
                try Task.checkCancellation()
                file.framePosition = max(file.framePosition, length - AVAudioFramePosition(capacity))
                if file.framePosition < length { try read() }
            }
        } else {
            while file.framePosition < length { try read() }
        }
        try Task.checkCancellation()
    }
}
