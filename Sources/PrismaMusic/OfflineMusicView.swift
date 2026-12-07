import SwiftUI

struct OfflineMusicStatus: View {
    @EnvironmentObject private var store: LibraryStore
    @State private var managing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                let bytes = store.offlineTracks.values.reduce(Int64.zero) { $0 + $1.bytes }
                Label(ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file), systemImage: "internaldrive")
                    .font(.callout).foregroundStyle(.secondary)
                Spacer()
                Button(store.t("offlineStorage")) { managing = true }.buttonStyle(.glass)
                    .disabled(store.offlineTracks.isEmpty)
            }
            if store.offlineDownloading {
                HStack {
                    ProgressView(value: Double(store.offlineDone), total: Double(max(1, store.offlineTotal)))
                        .accessibilityLabel(store.t("offlineSaving"))
                    Text("\(store.offlineDone) / \(store.offlineTotal)").monospacedDigit()
                    Button(store.t("cancel")) { store.cancelOfflineDownloads() }
                }.font(.caption)
            }
            if let message = store.offlineMessage {
                let warning = store.offlineFailures > 0 ? "\(store.t("verifyIssues")) \(store.offlineFailures) · " : ""
                Text(warning + message).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
        }.padding(14).prismaGlass(16)
            .sheet(isPresented: $managing) { OfflineStorageView().environmentObject(store) }
    }
}

private struct OfflineStorageView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(store.t("offlineStorage"), systemImage: "internaldrive").font(.title2.bold())
            Text(store.t("offlineStorageNote")).font(.caption).foregroundStyle(.secondary)
            List(store.offlineTracks.keys.sorted(), id: \.self) { id in
                if let entry = store.offlineTracks[id] {
                    HStack {
                        Text(store.track(for: id)?.title ?? entry.title).lineLimit(1)
                        Spacer()
                        Text(ByteCountFormatter.string(fromByteCount: entry.bytes, countStyle: .file))
                            .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        Button(store.t("offlineRemove")) { Task { await store.removeOffline(id) } }
                            .disabled(!store.canRemoveOffline(id))
                    }
                }
            }.frame(height: 240)
            if let message = store.offlineMessage {
                Text(message).font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Spacer()
                Button(store.t("closeUpdate")) { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }.padding(24).frame(width: 590)
    }
}
