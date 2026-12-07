import SwiftUI

struct ListeningSessionsView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var rename = false
    @State private var renameID: UUID?
    @State private var renamedValue = ""
    @State private var remove = false
    @State private var toRemove: ListeningSession?
    @State private var loadingSession = false
    @State private var unavailable = false

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label(store.t("savedSessions"), systemImage: "bookmark.square").font(.title2.bold())
            Text(store.t("sessionLoadNote")).font(.caption).foregroundStyle(.secondary)
            if store.listeningSessionsUnreadable {
                Text(store.t("sessionsUnreadable")).foregroundStyle(.secondary)
            } else {
                HStack {
                    TextField(store.t("sessionName"), text: $name)
                    Button(store.t("sessionSave"), action: save)
                        .buttonStyle(.glass)
                        .disabled(!store.canSaveListeningSession || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            if store.savedListeningSessions.isEmpty {
                ContentUnavailableView(store.t("sessionsEmpty"), systemImage: "bookmark")
                    .frame(height: 180)
            } else {
                List(store.savedListeningSessions) { session in
                    row(session)
                }.frame(height: 265)
            }
            Divider()
            HStack {
                Spacer()
                Button(store.t("closeUpdate")) { dismiss() }.keyboardShortcut(.cancelAction).disabled(loadingSession)
            }
        }
        .padding(24).frame(width: 610)
        .interactiveDismissDisabled(loadingSession)
        .alert(store.t("sessionRename"), isPresented: $rename) {
            TextField(store.t("sessionName"), text: $renamedValue)
            Button(store.t("cancel"), role: .cancel) {}
            Button(store.t("save")) {
                if let renameID { store.renameListeningSession(renameID, name: renamedValue) }
            }.disabled(renamedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .confirmationDialog(store.t("sessionRemove"), isPresented: $remove, presenting: toRemove) { session in
            Button(store.t("sessionRemove"), role: .destructive) { store.removeListeningSession(session.id) }
        } message: { session in
            Text(session.name)
        }
        .alert(store.t("sessionUnavailable"), isPresented: $unavailable) {
            Button("OK") {}
        }
    }

    private func save() {
        if store.saveListeningSession(name) { name = "" }
    }

    private func row(_ session: ListeningSession) -> some View {
        let track = store.track(for: session.trackID)
        let count = session.queue.count
        let canLoad = track != nil || session.queue.contains { store.track(for: $0) != nil }
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.name).font(.headline).lineLimit(1)
                if let track {
                    Text(track.title + " · " + clockText(session.offset(for: track)))
                        .font(.callout).lineLimit(1)
                }
                Text(store.songCountText(count) + " · " + session.savedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 8)
            Button(store.t("sessionLoad")) {
                loadingSession = true
                Task {
                    let loaded = await store.loadListeningSession(session.id)
                    loadingSession = false
                    if loaded { dismiss() } else { unavailable = true }
                }
            }
            .buttonStyle(.glass).disabled(!canLoad || loadingSession)
            .help(canLoad ? store.t("sessionLoad") : store.t("sessionUnavailable"))
            Menu {
                Button(store.t("sessionRename")) {
                    renameID = session.id
                    renamedValue = session.name
                    rename = true
                }
                Button(store.t("sessionRemove"), role: .destructive) {
                    toRemove = session
                    remove = true
                }
            } label: {
                Label(store.t("sessionActions"), systemImage: "ellipsis").labelStyle(.iconOnly)
            }.menuStyle(.borderlessButton).fixedSize().help(store.t("sessionActions"))
        }.padding(.vertical, 6)
    }
}
