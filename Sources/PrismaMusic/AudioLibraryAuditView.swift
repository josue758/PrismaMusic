import SwiftUI

struct AudioLibraryAuditView: View {
    @EnvironmentObject private var store: LibraryStore

    var body: some View {
        let report = store.audioAudit
        if report.total == 0 {
            ContentUnavailableView {
                Label(store.t("noResults"), systemImage: "waveform")
            } actions: {
                if store.hasActiveFilters {
                    Button(store.t("clear")) { store.clearFilters() }
                }
            }.frame(minHeight: 180)
        } else {
            VStack(alignment: .leading, spacing: 18) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                    ForEach(report.overview) { group in
                        Button {
                            store.showAudioAuditSongs(group.facet)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(group.count.formatted()).font(.title2.weight(.semibold).monospacedDigit())
                                Text(store.audioAuditLabel(group.facet)).font(.caption).foregroundStyle(.secondary)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                                .padding(13).prismaGlass(14)
                        }.buttonStyle(.plain).disabled(group.count == 0)
                            .accessibilityLabel(store.audioAuditLabel(group.facet))
                            .accessibilityValue(store.songCountText(group.count))
                    }
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 14, alignment: .top)], spacing: 14) {
                    breakdown("format", groups: report.codecs, total: report.total)
                    breakdown("sampleRate", groups: report.sampleRates, total: report.total)
                    breakdown("auditLosslessDepth", groups: report.bitDepths, total: report.total)
                }
            }
        }
    }

    private func breakdown(_ key: String, groups: [AudioLibraryAudit.Group], total: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: store.t(key))
            if groups.isEmpty {
                Text(store.t("auditNoMeasurements")).font(.caption).foregroundStyle(.secondary)
            }
            ForEach(groups) { group in
                Button {
                    store.showAudioAuditSongs(group.facet)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text(store.audioAuditLabel(group.facet)).font(.callout)
                            Spacer(minLength: 0)
                            Text(group.count.formatted()).monospacedDigit().foregroundStyle(.secondary)
                            Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
                        }
                        ProgressView(value: Double(group.count), total: Double(total))
                            .controlSize(.mini).accessibilityHidden(true)
                    }.contentShape(Rectangle())
                }.buttonStyle(.plain)
                    .accessibilityLabel(store.audioAuditLabel(group.facet))
                    .accessibilityValue(store.songCountText(group.count))
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14).prismaGlass(16)
    }
}
