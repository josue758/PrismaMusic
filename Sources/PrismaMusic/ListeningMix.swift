import Foundation

enum ListeningMix: String, CaseIterable, Sendable {
    case mostPlayed = "mixMostPlayed"
    case varied = "mixVaried"
    case rediscover = "mixRediscover"

    func tracks(
        from library: [Track], events: [ListeningEvent], limit: Int, search: String = "",
        now: Date = .now, calendar: Calendar = .current
    ) -> [Track] {
        guard limit > 0 else { return [] }
        let visible = library.filter { $0.hiddenDuplicate != true }
        if self == .rediscover {
            let cutoff = calendar.date(byAdding: .day, value: -30, to: now) ?? now
            let candidates = LibraryQuery.filter(visible, search: search).compactMap { track -> (Track, Date)? in
                guard let played = track.lastPlayed, played <= cutoff else { return nil }
                return (track, played)
            }
            return candidates.sorted { left, right in
                if left.0.favorite != right.0.favorite { return left.0.favorite }
                if left.1 != right.1 { return left.1 < right.1 }
                return left.0.id < right.0.id
            }.prefix(limit).map { $0.0 }
        }

        let counts = Dictionary(grouping: events, by: \.trackID).mapValues { group in
            (total: group.count, latest: group.map(\.startedAt).max() ?? .distantPast)
        }
        let ranked = visible.compactMap { track in counts[track.id].map { (track, $0) } }
            .sorted { left, right in
                if left.1.total != right.1.total { return left.1.total > right.1.total }
                if left.1.latest != right.1.latest { return left.1.latest > right.1.latest }
                return left.0.id < right.0.id
            }.map { $0.0 }
        if self == .mostPlayed { return Array(ranked.prefix(limit)) }

        var artists: [String] = []
        var byArtist: [String: [Track]] = [:]
        for track in ranked {
            let artist = ArtistIdentity.names(track.artist).first ?? track.artist
            let key = artist.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            if byArtist[key] == nil { artists.append(key) }
            byArtist[key, default: []].append(track)
        }
        let groups = artists.compactMap { byArtist[$0] }
        let rounds = groups.map(\.count).max() ?? 0
        var mix: [Track] = []
        for round in 0..<rounds {
            for group in groups where group.indices.contains(round) {
                mix.append(group[round])
                if mix.count == limit { return mix }
            }
        }
        return mix
    }
}
