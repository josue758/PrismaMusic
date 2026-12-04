import Charts
import SwiftUI

struct ListeningHistoryView: View {
    @EnvironmentObject private var store: LibraryStore
    @State private var days = 7
    @State private var limit = 40
    @State private var report = ListeningHistoryReport()
    @State private var confirmClear = false
    @State private var mix: MixSeed?

    private struct MixSeed: Identifiable {
        let id = UUID()
        let events: [ListeningEvent]
        let search: String
        let days: Int
    }

    private struct Query: Equatable {
        var revision: Int
        var search: String
        var days: Int
        var today: Date
    }

    var body: some View {
        let query = Query(
            revision: store.listeningHistoryRevision, search: store.search, days: days,
            today: Calendar.current.startOfDay(for: .now))
        VStack(alignment: .leading, spacing: 20) {
            controls
            if store.listeningHistoryUnreadable {
                Text(store.t("historyUnreadable")).foregroundStyle(.secondary)
            } else if report.events.isEmpty {
                ContentUnavailableView {
                    Label(store.t("historyEmpty"), systemImage: "clock")
                } description: {
                    Text(store.t(store.search.isEmpty ? "historyEmptyNote" : "noResults"))
                }.frame(minHeight: 200)
            } else {
                HStack(spacing: 10) {
                    metric("historyStarts", value: report.events.count, icon: "play.circle")
                    metric("historyUnique", value: report.uniqueTracks, icon: "music.note.list")
                    metric("historyActiveDays", value: report.days.filter { $0.count > 0 }.count, icon: "calendar")
                }
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: store.t("historyByDay"))
                    Chart(report.days) { day in
                        BarMark(x: .value(store.t("historyDay"), day.date, unit: .day),
                                y: .value(store.t("historyStarts"), day.count))
                            .foregroundStyle(store.effectiveAccent.gradient)
                            .accessibilityLabel(day.date.formatted(date: .abbreviated, time: .omitted))
                            .accessibilityValue(day.count.formatted())
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: days == 7 ? 1 : 5)) {
                            AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                        }
                    }
                    .frame(height: 168)
                }.padding(16).prismaGlass(18)
                HStack(alignment: .top, spacing: 12) {
                    ranking("historyTopTracks", rows: report.topTracks)
                    if !report.topArtists.isEmpty { ranking("historyTopArtists", rows: report.topArtists) }
                }
                SectionHeading(title: store.t("historyTimeline"))
                LazyVStack(spacing: 5) {
                    ForEach(report.events.prefix(limit)) { event in historyRow(event) }
                }
                if limit < report.events.count {
                    Button(store.t("historyShowMore")) { limit += 40 }.buttonStyle(.glass)
                }
            }
        }
        .environment(\.locale, Locale(identifier: store.language.rawValue))
        .task(id: query) {
            let events = store.listeningHistory
            let result = await Task.detached(priority: .userInitiated) {
                ListeningHistoryReport(events: events, search: query.search, days: query.days)
            }.value
            guard !Task.isCancelled else { return }
            report = result
        }
        .onChange(of: days) { limit = 40 }
        .onChange(of: store.search) { limit = 40 }
        .sheet(item: $mix) { seed in
            ListeningMixView(events: seed.events, search: seed.search, days: seed.days).environmentObject(store)
        }
        .confirmationDialog(store.t("historyClear"), isPresented: $confirmClear) {
            Button(store.t("historyClear"), role: .destructive) { store.clearListeningHistory() }
        } message: {
            Text(store.t("historyClearNote"))
        }
    }

    private var controls: some View {
        HStack {
            Picker(store.t("historyPeriod"), selection: $days) {
                Text(store.t("historyWeek")).tag(7)
                Text(store.t("historyMonth")).tag(30)
            }.pickerStyle(.segmented).labelsHidden().frame(maxWidth: 270)
            Spacer()
            Button {
                mix = MixSeed(
                    events: ListeningHistoryReport.matching(store.listeningHistory, search: store.search, days: days),
                    search: store.search, days: days)
            } label: {
                Label(store.t("historyMix"), systemImage: "music.note.list")
            }.buttonStyle(.glass)
            Menu {
                Toggle(store.t("historyRecord"), isOn: $store.preferences.recordListeningHistory)
                Button(store.t("historyClear"), role: .destructive) { confirmClear = true }
                    .disabled(store.listeningHistory.isEmpty && !store.listeningHistoryUnreadable)
            } label: {
                Label(store.t("settings"), systemImage: "ellipsis.circle").labelStyle(.iconOnly)
            }.menuStyle(.borderlessButton).fixedSize().help(store.t("settings"))
        }
    }

    private func metric(_ key: String, value: Int, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Label(store.t(key), systemImage: icon).font(.caption).foregroundStyle(.secondary)
            Text(value.formatted()).font(.title2.weight(.semibold).monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(12).prismaGlass(14)
        .accessibilityElement(children: .combine)
    }

    private func ranking(_ title: String, rows: [ListeningHistoryReport.Ranking]) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            SectionHeading(title: store.t(title))
            ForEach(rows) { row in
                HStack {
                    VStack(alignment: .leading) {
                        Text(row.title).lineLimit(1)
                        if !row.subtitle.isEmpty { Text(row.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
                    }
                    Spacer(minLength: 8)
                    Text(row.count.formatted()).monospacedDigit().foregroundStyle(.secondary)
                }.font(.callout)
            }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14).prismaGlass(16)
    }

    private func historyRow(_ event: ListeningEvent) -> some View {
        let track = store.track(for: event.trackID)
        return HStack(spacing: 10) {
            ArtworkView(track: track).frame(width: 36, height: 36).accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(track?.title ?? event.title).font(.callout.weight(.medium)).lineLimit(1)
                Text(store.displayArtist(track?.artist ?? event.artist)).font(.caption).foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 6)
            Text(event.startedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            if let track {
                Button { store.play(track) } label: { Image(systemName: "play.fill") }
                    .buttonStyle(.plain).help(store.t("play")).accessibilityLabel(store.t("play") + " " + track.title)
            }
        }.padding(.horizontal, 9).padding(.vertical, 5)
    }
}
