import SwiftUI

struct ListeningMixView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let events: [ListeningEvent]
    let search: String
    let days: Int
    @State private var mode: ListeningMix
    @State private var limit = 25
    @State private var name = ""
    @State private var preview: [Track] = []
    @State private var ready: Query?

    private struct Query: Equatable {
        let mode: ListeningMix
        let limit: Int
    }

    init(events: [ListeningEvent], search: String, days: Int) {
        self.events = events
        self.search = search
        self.days = days
        _mode = State(initialValue: events.isEmpty ? .rediscover : .mostPlayed)
    }

    var body: some View {
        let query = Query(mode: mode, limit: limit)
        let isReady = ready == query
        VStack(alignment: .leading, spacing: 15) {
            Label(store.t("historyMix"), systemImage: "music.note.list").font(.title2.bold())
            Picker(store.t("mixKind"), selection: $mode) {
                ForEach(ListeningMix.allCases, id: \.self) { mode in
                    Text(store.t(mode.rawValue)).tag(mode)
                }
            }.pickerStyle(.segmented).labelsHidden()
            HStack {
                Text(store.t(mode.rawValue + "Note")).font(.caption).foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Picker(store.t("mixLimit"), selection: $limit) {
                    ForEach([10, 25, 50], id: \.self) { value in
                        Text(store.songCountText(value)).tag(value)
                    }
                }.fixedSize()
            }
            if mode != .rediscover || !search.isEmpty {
                let scope = [
                    mode == .rediscover ? "" : store.t(days == 7 ? "historyWeek" : "historyMonth"), search,
                ].filter { !$0.isEmpty }.joined(separator: " · ")
                Text(scope).font(.caption).foregroundStyle(.secondary)
            }
            if isReady && !preview.isEmpty {
                Text(store.songCountText(preview.count) + " · " + collectionTimeText(preview.reduce(0) { $0 + $1.duration }))
                    .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                List(preview) { track in
                    HStack(spacing: 10) {
                        ArtworkView(track: track).frame(width: 34, height: 34).accessibilityHidden(true)
                        VStack(alignment: .leading) {
                            Text(track.title).lineLimit(1)
                            Text(store.displayArtist(track.artist)).foregroundStyle(.secondary)
                                .font(.caption).lineLimit(1)
                        }
                        Spacer()
                        Text(clockText(track.duration)).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                    }
                }.frame(height: 240)
            } else if isReady {
                ContentUnavailableView(store.t("mixEmpty"), systemImage: "music.note.list")
                    .frame(height: 250)
            } else {
                ProgressView().frame(maxWidth: .infinity).frame(height: 250)
            }
            HStack {
                TextField(store.t("playlistName"), text: $name, prompt: Text(store.t(mode.rawValue)))
                Button(store.t("mixSave")) {
                    let tracks = currentPreview
                    guard !tracks.isEmpty else { return }
                    let label = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    store.saveManualPlaylist(label.isEmpty ? store.t(mode.rawValue) : label, ids: tracks.map(\.id))
                    dismiss()
                }.disabled(!isReady || preview.isEmpty)
            }
            Divider()
            HStack {
                Button(store.t("closeUpdate")) { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                Button(store.t("addQueue")) {
                    store.enqueue(currentPreview)
                    dismiss()
                }.disabled(!isReady || preview.isEmpty)
                Button(store.t("mixPlay")) {
                    let tracks = currentPreview
                    guard let first = tracks.first else { return }
                    store.play(first, in: tracks)
                    dismiss()
                }.buttonStyle(.glassProminent).disabled(!isReady || preview.isEmpty)
            }
        }
        .padding(24).frame(width: 630)
        .task(id: query) {
            let tracks = store.tracks
            let events = events
            let search = search
            let result = await Task.detached(priority: .userInitiated) {
                query.mode.tracks(from: tracks, events: events, limit: query.limit, search: search)
            }.value
            guard !Task.isCancelled else { return }
            preview = result
            ready = query
        }
    }

    private var currentPreview: [Track] {
        preview.compactMap { store.track(for: $0.id) }.filter { $0.hiddenDuplicate != true }
    }
}
