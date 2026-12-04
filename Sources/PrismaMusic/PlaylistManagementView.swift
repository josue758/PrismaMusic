import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

struct PlaylistImportView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let preview: PlaylistImport
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(store.t("importPlaylist"), systemImage: "text.badge.plus").font(.title2.bold())
            TextField(store.t("playlistName"), text: $name)
            Text("\(store.songCountText(preview.tracks.count)) · \(store.t("playlistRelocated")) \(preview.relocated) · \(store.t("playlistUnmatched")) \(preview.unmatched.count)")
                .font(.caption).foregroundStyle(.secondary)
            List {
                ForEach(preview.tracks) { track in
                    LabeledContent(track.title, value: store.displayArtist(track.artist))
                }
                ForEach(Array(preview.unmatched.enumerated()), id: \.offset) { row in
                    Label(row.element, systemImage: "exclamationmark.circle").foregroundStyle(.secondary)
                }
            }.frame(height: 230)
            HStack {
                Button(store.t("cancel")) { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                Button(store.t("importPlaylist")) {
                    store.saveManualPlaylist(name, ids: preview.tracks.map(\.id))
                    dismiss()
                }.buttonStyle(.glassProminent).keyboardShortcut(.defaultAction)
                    .disabled(preview.tracks.isEmpty || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }.padding(24).frame(width: 540)
            .onAppear { name = preview.name }
    }
}

private struct PlaylistDrag: Codable, Transferable {
    let editor: UUID
    let ids: Set<String>

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: UTType(exportedAs: "local.prisma.music.playlist-selection"))
    }
}

struct PlaylistManagementView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let playlist: Playlist
    @State private var ids: [String]
    @State private var name: String
    @State private var selected = Set<String>()
    @State private var dragEditor = UUID()
    @State private var dropTarget: String?

    init(playlist: Playlist) {
        self.playlist = playlist
        var seen = Set<String>()
        _ids = State(initialValue: playlist.trackIDs.filter { seen.insert($0).inserted })
        _name = State(initialValue: playlist.name)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(store.t("managePlaylist"), systemImage: "music.note.list").font(.title2.bold())
            TextField(store.t("playlistName"), text: $name)
            HStack {
                Text(store.songCountText(ids.count))
                Spacer()
                if !selected.isEmpty {
                    Text(store.t("selectedTrackCount").replacingOccurrences(of: "%@", with: store.songCountText(selected.count)))
                        .foregroundStyle(store.effectiveAccent)
                }
            }.font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            List(selection: $selected) {
                ForEach(ids, id: \.self) { id in
                    row(id)
                        .tag(id)
                        .contentShape(Rectangle())
                        .draggable(PlaylistDrag(editor: dragEditor, ids: selected.contains(id) ? selected : [id]))
                        .dropDestination(for: PlaylistDrag.self) { items, _ in drop(items, before: id) } isTargeted: {
                            if $0 { dropTarget = id }
                            else if dropTarget == id { dropTarget = nil }
                        }
                        .overlay(alignment: .top) {
                            if dropTarget == id { Rectangle().fill(store.effectiveAccent).frame(height: 2) }
                        }
                }
                if !ids.isEmpty {
                    Text(store.t("dropAtPlaylistEnd")).font(.caption).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 22)
                        .dropDestination(for: PlaylistDrag.self) { items, _ in
                            _ = drop(items, before: nil)
                        }
                }
            }
            .frame(height: 290)
            .onDeleteCommand(perform: removeSelection)
            HStack {
                Button {
                    ids = SongSelection.stepped(selected, in: ids, up: true)
                } label: {
                    Label(store.t("moveUp"), systemImage: "chevron.up")
                }.disabled(selected.isEmpty || ids.first.map(selected.contains) == true)
                Button {
                    ids = SongSelection.stepped(selected, in: ids, up: false)
                } label: {
                    Label(store.t("moveDown"), systemImage: "chevron.down")
                }.disabled(selected.isEmpty || ids.last.map(selected.contains) == true)
                Spacer()
                Button(store.t("removeFromPlaylist"), action: removeSelection).disabled(selected.isEmpty)
            }
            HStack {
                Button(store.t("cancel")) { dismiss() }.keyboardShortcut(.cancelAction)
                Spacer()
                Button(store.t("save")) {
                    store.saveManualPlaylist(name, ids: ids, replacing: playlist.id)
                    dismiss()
                }.buttonStyle(.glassProminent).keyboardShortcut(.defaultAction)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }.padding(24).frame(width: 530)
    }

    private func row(_ id: String) -> some View {
        let track = store.track(for: id)
        return HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(track?.title ?? URL(fileURLWithPath: id).lastPathComponent).lineLimit(1)
                Text(track.map { store.displayArtist($0.artist) } ?? store.t("outsideLibrary"))
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            if let duration = track?.duration, duration.isFinite, duration > 0 {
                Text(clockText(duration)).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            }
        }
    }

    private func drop(_ items: [PlaylistDrag], before id: String?) -> Bool {
        guard let drag = items.first, drag.editor == dragEditor,
            let order = SongSelection.reordered(drag.ids, in: ids, before: id)
        else { return false }
        ids = order
        return true
    }

    private func removeSelection() {
        ids.removeAll(where: selected.contains)
        selected.removeAll()
    }
}
