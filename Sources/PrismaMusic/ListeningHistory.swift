import Foundation

struct ListeningEvent: Identifiable, Codable, Equatable, Sendable {
    static let maximumCount = 5_000
    let id: UUID
    var trackID: String
    let title: String
    let artist: String
    let album: String
    let startedAt: Date

    init(track: Track, at date: Date) {
        id = UUID()
        trackID = track.id
        title = track.title
        artist = track.artist
        album = track.album
        startedAt = date
    }
}

struct ListeningHistoryReport: Sendable {
    struct Day: Identifiable, Sendable {
        var id: Date { date }
        var date: Date
        var count: Int
    }

    struct Ranking: Identifiable, Sendable {
        var id: String
        var title: String
        var subtitle = ""
        var count: Int
    }

    var events: [ListeningEvent]
    var days: [Day]
    var uniqueTracks: Int
    var topTracks: [Ranking]
    var topArtists: [Ranking]

    init(events: [ListeningEvent] = [], search: String = "", days count: Int = 7,
        now: Date = .now, calendar: Calendar = .current
    ) {
        let today = calendar.startOfDay(for: now)
        let dates = (0..<count).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        self.events = Self.matching(events, search: search, days: count, now: now, calendar: calendar)
        let daily = Dictionary(grouping: self.events) { calendar.startOfDay(for: $0.startedAt) }
        days = dates.map { .init(date: $0, count: daily[$0]?.count ?? 0) }

        let tracks = Dictionary(grouping: self.events, by: \.trackID)
        uniqueTracks = tracks.count
        topTracks = Self.rank(tracks.map { id, group in
            .init(id: id, title: group[0].title, subtitle: group[0].artist, count: group.count)
        })
        var artists: [String: Int] = [:]
        for event in self.events {
            for artist in Set(ArtistIdentity.names(event.artist)) { artists[artist, default: 0] += 1 }
        }
        topArtists = Self.rank(artists.map { .init(id: $0.key, title: $0.key, count: $0.value) })
    }

    static func matching(
        _ events: [ListeningEvent], search: String, days: Int, now: Date = .now, calendar: Calendar = .current
    ) -> [ListeningEvent] {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -max(0, days - 1), to: today) ?? today
        let words = search.split(whereSeparator: \.isWhitespace).map(String.init)
        return events.reversed().filter { event in
            guard event.startedAt >= start, event.startedAt <= now else { return false }
            guard !words.isEmpty else { return true }
            let metadata = [event.title, event.artist, event.album].joined(separator: " ")
            return words.allSatisfy { metadata.localizedStandardContains($0) }
        }
    }

    private static func rank(_ values: [Ranking]) -> [Ranking] {
        Array(values.sorted {
            if $0.count != $1.count { return $0.count > $1.count }
            let title = $0.title.localizedStandardCompare($1.title)
            return title == .orderedSame ? $0.id < $1.id : title == .orderedAscending
        }.prefix(5))
    }
}
