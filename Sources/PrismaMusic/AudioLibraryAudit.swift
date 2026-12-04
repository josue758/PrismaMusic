import Foundation

enum AudioAuditFacet: Hashable {
    case codec(String)
    case sampleRate(Int)
    case bitDepth(Int)
    case lossless
    case highRateLossless
    case incomplete

    func matches(_ track: Track) -> Bool {
        switch self {
        case .codec(let value): return track.codecLabel == value
        case .sampleRate(let value): return track.sampleRateHertz == value
        case .bitDepth(let value): return Self.losslessDepth(track) == value
        case .lossless: return track.isLossless
        case .highRateLossless: return track.isLossless && (track.sampleRateHertz ?? 0) > 48_000
        case .incomplete:
            return track.format?.isEmpty != false || track.sampleRateHertz == nil
                || (track.isLossless && Self.losslessDepth(track) == nil)
        }
    }

    static func losslessDepth(_ track: Track) -> Int? {
        guard track.isLossless, let depth = track.bitDepth, (1...64).contains(depth) else { return nil }
        return depth
    }
}

struct AudioLibraryAudit {
    struct Group: Identifiable {
        var id: AudioAuditFacet { facet }
        let facet: AudioAuditFacet
        let count: Int
    }

    let total: Int
    let overview: [Group]
    let codecs: [Group]
    let sampleRates: [Group]
    let bitDepths: [Group]

    init(tracks: [Track]) {
        var codecs: [String: Int] = [:]
        var rates: [Int: Int] = [:]
        var depths: [Int: Int] = [:]
        var lossless = 0
        var highRate = 0
        var incomplete = 0
        for track in tracks {
            let codec = track.codecLabel
            if !codec.isEmpty { codecs[codec, default: 0] += 1 }
            if let rate = track.sampleRateHertz { rates[rate, default: 0] += 1 }
            if let depth = AudioAuditFacet.losslessDepth(track) { depths[depth, default: 0] += 1 }
            if track.isLossless { lossless += 1 }
            if AudioAuditFacet.highRateLossless.matches(track) { highRate += 1 }
            if AudioAuditFacet.incomplete.matches(track) { incomplete += 1 }
        }
        total = tracks.count
        overview = [
            .init(facet: .lossless, count: lossless),
            .init(facet: .highRateLossless, count: highRate),
            .init(facet: .incomplete, count: incomplete),
        ]
        self.codecs = codecs.sorted { left, right in
            left.value == right.value ? left.key < right.key : left.value > right.value
        }.map { .init(facet: .codec($0.key), count: $0.value) }
        sampleRates = rates.sorted { $0.key < $1.key }.map { .init(facet: .sampleRate($0.key), count: $0.value) }
        bitDepths = depths.sorted { $0.key < $1.key }.map { .init(facet: .bitDepth($0.key), count: $0.value) }
    }
}
