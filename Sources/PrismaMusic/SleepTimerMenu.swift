import SwiftUI

struct SleepTimerActions: View {
    @ObservedObject var store: LibraryStore

    var body: some View {
        ForEach(LibraryStore.sleepTimerPresets, id: \.self) { minutes in
            Button("\(minutes) min") { store.setSleepTimer(minutes: minutes) }
        }
        Divider()
        Toggle(store.t("stopAfter"), isOn: $store.stopAfterCurrent)
        Button(store.t("cancelTimer")) { store.cancelSleepTimer() }
            .disabled(!store.sleepTimerActive)
    }
}

struct SleepTimerMenu: View {
    @EnvironmentObject private var store: LibraryStore
    var showsCountdown = false

    var body: some View {
        Menu {
            SleepTimerActions(store: store)
        } label: {
            Label {
                Text(store.t("sleepTimer"))
            } icon: {
                HStack(spacing: 4) {
                    Image(systemName: store.sleepTimerActive ? "moon.fill" : "moon")
                        .font(.system(size: 12)).accessibilityHidden(true)
                    if showsCountdown, let time = store.sleepTimerTime {
                        Text(time).font(.caption2.monospacedDigit())
                    }
                }
                .frame(minWidth: 20, minHeight: 22)
                .foregroundStyle(store.sleepTimerActive ? store.effectiveAccent : .secondary)
            }
            .labelStyle(.iconOnly)
        }
        .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        .help("\(store.t("sleepTimer")) · \(store.sleepTimerStatus)")
        .accessibilityLabel(store.t("sleepTimer")).accessibilityValue(store.sleepTimerStatus)
    }
}
