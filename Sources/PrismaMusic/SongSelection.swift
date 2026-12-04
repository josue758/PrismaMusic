import Foundation

/// Browsing never starts playback or wraps to the other end of the collection.
enum SongSelection {
    static func moved(from current: String?, in ids: [String], by direction: Int) -> String? {
        guard !ids.isEmpty else { return nil }
        guard let current, let index = ids.firstIndex(of: current) else { return direction < 0 ? ids.last : ids.first }
        let next = direction < 0 ? max(0, index - 1) : min(ids.count - 1, index + 1)
        return ids[next]
    }

    static func reordered(_ selection: Set<String>, in ids: [String], before destination: String?) -> [String]? {
        let moving = ids.filter(selection.contains)
        guard !moving.isEmpty, moving.count == selection.count else { return nil }
        var order = ids.filter { !selection.contains($0) }
        if let destination {
            guard let index = order.firstIndex(of: destination) else { return nil }
            order.insert(contentsOf: moving, at: index)
        } else {
            order.append(contentsOf: moving)
        }
        return order == ids ? nil : order
    }

    static func stepped(_ selection: Set<String>, in ids: [String], up: Bool) -> [String] {
        let indices = ids.indices.filter { selection.contains(ids[$0]) }
        guard let first = indices.first, let last = indices.last,
            up ? first > 0 : last + 1 < ids.count
        else { return ids }
        var order = ids
        let step = up ? -1 : 1
        for index in up ? indices : Array(indices.reversed()) {
            order.swapAt(index, index + step)
        }
        return order
    }
}
