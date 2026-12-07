import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct AudioVerificationSelection: Identifiable {
    let id = UUID()
    let tracks: [Track]
    var mode: AudioVerificationMode = .quick
}

struct AudioFileVerificationView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let selection: AudioVerificationSelection
    @State private var mode: AudioVerificationMode = .quick
    @State private var report: AudioVerificationReport?
    @State private var currentTitle = ""
    @State private var task: Task<Void, Never>?
    @State private var stopping = false
    @State private var exportError: String?

    init(selection: AudioVerificationSelection) {
        self.selection = selection
        _mode = State(initialValue: selection.mode)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label(store.t("verifyAudio"), systemImage: "checkmark.shield").font(.title2.bold())
            Text(store.songCountText(selection.tracks.count)).font(.callout).foregroundStyle(.secondary)
            Picker(store.t("verifyMode"), selection: $mode) {
                ForEach(AudioVerificationMode.allCases, id: \.self) { mode in
                    Text(store.t(mode.rawValue)).tag(mode)
                }
            }.pickerStyle(.segmented).disabled(task != nil)
            Text(store.t(mode.rawValue + "Note")).font(.caption).foregroundStyle(.secondary)
            if let report {
                Text(summary(report)).font(.callout.monospacedDigit())
                if task != nil {
                    ProgressView(value: Double(report.checked), total: Double(max(report.total, 1)))
                    Text(stopping ? store.t("verifyStopping") : currentTitle)
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                } else {
                    if report.cancelled {
                        Text(store.t("verifyPartial")).font(.caption).foregroundStyle(.secondary)
                    }
                    if !report.issues.isEmpty {
                        issues(report.issues)
                        if report.failed > report.issues.count {
                            Text(store.t("verifyIssueLimit").replacingOccurrences(of: "%@", with: report.issues.count.formatted()))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Divider()
            HStack {
                Button(store.t("closeUpdate")) { dismiss() }.keyboardShortcut(.cancelAction).disabled(task != nil)
                if let report, task == nil, report.checked > 0 {
                    Button(store.t("verifyExport")) { export(report) }
                }
                Spacer()
                if let task {
                    Button(store.t("verifyStop")) {
                        stopping = true
                        task.cancel()
                    }.disabled(stopping)
                } else {
                    Button(store.t(mode == .metadata ? "verifyMetadata" : "verifyStart"), action: start)
                        .buttonStyle(.glassProminent).keyboardShortcut(.defaultAction)
                        .disabled(selection.tracks.isEmpty || (mode == .metadata && !store.canRefreshAudioDetails))
                }
            }
        }
        .padding(24).frame(width: 620)
        .interactiveDismissDisabled(task != nil)
        .onChange(of: mode) { report = nil }
        .onDisappear { task?.cancel() }
        .alert(store.t("verifyExport"), isPresented: Binding(
            get: { exportError != nil }, set: { if !$0 { exportError = nil } })
        ) {
            Button("OK") { exportError = nil }
        } message: { Text(exportError ?? "") }
    }

    private func start() {
        let mode = mode
        let tracks = selection.tracks
        currentTitle = ""
        stopping = false
        report = .init(total: tracks.count)
        task = Task { @MainActor in
            let update: @Sendable (AudioVerificationReport, String) async -> Void = { value, title in
                await MainActor.run {
                    report = value
                    currentTitle = title
                }
            }
            if mode == .metadata {
                report = await store.refreshAudioDetails(ids: Set(tracks.map(\.id)), progress: update)
                task = nil
                return
            }
            let worker = Task.detached(priority: .utility) {
                await AudioFileVerification.run(tracks, mode: mode, progress: update)
            }
            report = await withTaskCancellationHandler {
                await worker.value
            } onCancel: {
                worker.cancel()
            }
            task = nil
        }
    }

    private func issues(_ issues: [AudioVerificationReport.Issue]) -> some View {
        List(issues) { issue in
            VStack(alignment: .leading, spacing: 4) {
                Text(issue.title).font(.callout.weight(.medium)).lineLimit(1)
                Text(store.t(issue.reason.rawValue)).font(.caption)
                Text(issue.details ?? issue.url.path).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }.contextMenu {
                Button(store.t("copyPath")) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(issue.url.path, forType: .string)
                }
            }
        }.frame(height: min(240, CGFloat(issues.count) * 76))
    }

    private func summary(_ report: AudioVerificationReport) -> String {
        "\(store.t("verifyChecked")) \(report.checked)/\(report.total) · "
            + "\(store.t(mode == .metadata ? "verifyRefreshed" : "verifyPassed")) \(report.succeeded) · "
            + "\(store.t("verifyIssues")) \(report.failed)"
    }

    private func export(_ report: AudioVerificationReport) {
        let header = summary(report)
        let lines = report.issues.map {
            [$0.title, $0.url.path, store.t($0.reason.rawValue), $0.details ?? ""]
                .filter { !$0.isEmpty }.joined(separator: "\n")
        }
        let omitted = report.failed - report.issues.count
        let footer = omitted > 0
            ? store.t("verifyIssueLimit").replacingOccurrences(of: "%@", with: report.issues.count.formatted()) : ""
        let content = ([header] + lines + [footer]).filter { !$0.isEmpty }.joined(separator: "\n\n") + "\n"
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "Prisma Audio Verification.txt"
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do { try content.write(to: url, atomically: true, encoding: .utf8) }
            catch { exportError = error.localizedDescription }
        }
    }
}
