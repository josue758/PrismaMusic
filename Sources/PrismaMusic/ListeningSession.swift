import Foundation

struct ListeningSession: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    let savedAt: Date
    var queue: [String]
    var trackID: String
    var position: Double
    let shuffle: Bool
    let repeatMode: Int

    init(name: String, queue: [String], trackID: String, position: Double, shuffle: Bool, repeatMode: Int) {
        id = UUID()
        savedAt = .now
        self.name = name
        self.queue = queue
        self.trackID = trackID
        self.position = position
        self.shuffle = shuffle
        self.repeatMode = repeatMode
    }

    func offset(for track: Track) -> Double {
        guard track.id == trackID, position.isFinite, track.duration.isFinite else { return 0 }
        return min(max(0, track.duration), max(0, position))
    }
}
