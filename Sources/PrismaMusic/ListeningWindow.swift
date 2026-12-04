import AppKit
import SwiftUI

@MainActor
final class ListeningWindowController: NSObject, NSWindowDelegate {
    private(set) var window: NSWindow?
    private weak var libraryWindow: NSWindow?
    private var entering = false
    private var closeAfterExit = false
    func show(store: LibraryStore) {
        let title = "Prisma Music · " + store.t(store.fullScreenVisualizer ? "visualizer" : "listeningStage")
        if let window {
            window.title = title
            window.makeKeyAndOrderFront(nil)
            if !entering && !window.styleMask.contains(.fullScreen) {
                entering = true
                window.toggleFullScreen(nil)
            }
            return
        }
        libraryWindow = NSApp.keyWindow
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1200, height: 820),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView], backing: .buffered,
            defer: false)
        window.title = title
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.backgroundColor = .black
        window.appearance = NSAppearance(named: .darkAqua)
        window.minSize = NSSize(width: 920, height: 680)
        window.collectionBehavior = [.fullScreenPrimary]
        window.isReleasedWhenClosed = false
        window.delegate = self
        let hostingView = NSHostingView(
            rootView: FullScreenStage().environmentObject(store).tint(store.effectiveAccent))
        hostingView.sizingOptions = []
        hostingView.autoresizingMask = [.width, .height]
        window.contentView = hostingView
        self.window = window
        window.center()
        window.makeKeyAndOrderFront(nil)
        entering = true
        Task { @MainActor [weak self, weak window] in
            await Task.yield()
            guard let self, let window, self.window === window else { return }
            window.toggleFullScreen(nil)
        }
    }
    func close() {
        guard let window else { return }
        if entering {
            closeAfterExit = true
            return
        }
        if window.styleMask.contains(.fullScreen) {
            closeAfterExit = true
            window.toggleFullScreen(nil)
        } else {
            window.close()
        }
    }
    func windowDidEnterFullScreen(_ notification: Notification) {
        entering = false
        if closeAfterExit { window?.toggleFullScreen(nil) }
    }
    func windowDidFailToEnterFullScreen(_ window: NSWindow) {
        entering = false
        if closeAfterExit { window.close() }
    }
    func windowDidExitFullScreen(_ notification: Notification) {
        if closeAfterExit { window?.close() }
    }
    func windowWillClose(_ notification: Notification) {
        window = nil
        entering = false
        closeAfterExit = false
        libraryWindow?.makeKeyAndOrderFront(nil)
    }
}

private struct FullScreenStage: View {
    @EnvironmentObject private var store: LibraryStore
    var body: some View {
        if store.fullScreenVisualizer { VisualizerStage() } else { ListeningStageView() }
    }
}

private struct VisualizerStage: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var reconnect: LibraryStore.NASRetry?
    var body: some View {
        ZStack {
            Color.black
            VisualizerCanvas(level: store.level, playing: store.isPlaying, color: store.effectiveAccent,
                             bands: store.visualizerBands)
            VStack(spacing: 12) {
                HStack {
                    Button {
                        store.closeListeningWindow()
                    } label: {
                        Label(store.t("backToLibrary"), systemImage: "arrow.down.right.and.arrow.up.left")
                    }.buttonStyle(.glass)
                    Spacer()
                    VisualizerOptionsButton()
                }
                NASRecoveryBanner { reconnect = $0 }
                Spacer()
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        ArtworkView(track: store.current).frame(width: 58, height: 58)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading) {
                            Text(store.current?.title ?? store.t("choose")).font(.headline).lineLimit(1)
                            if let track = store.current {
                                PlaybackArtistLink(track: track) { store.closeListeningWindow() }
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                    }
                    ListeningStageTransport()
                }.padding(20).prismaGlass(24, tinted: true)
            }.padding(.horizontal, 40).padding(.vertical, 34)
        }.ignoresSafeArea()
            .environment(\.colorScheme, .dark)
            .onChange(of: store.preferences.animateVisualizer && !reduceMotion, initial: true) { _, enabled in
                store.setVisualizerSpectrumActive(enabled)
            }
            .onDisappear { store.setVisualizerSpectrumActive(false) }
            .onExitCommand { store.closeListeningWindow() }
            .sheet(item: $reconnect) { retry in
                NASView(retry: retry, initialAddress: store.rememberedServer(for: retry)?.absoluteString ?? "smb://")
                    .environmentObject(store)
            }
            .onChange(of: store.nasRetry?.id) { _, id in
                if reconnect?.id != id { reconnect = nil }
            }
    }
}

struct ListeningStageView: View {
    @EnvironmentObject private var store: LibraryStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showLyrics = true
    @State private var nasReconnectSheet: LibraryStore.NASRetry?
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                PrismaBackdrop()
                VStack(spacing: 28) {
                    header
                    NASRecoveryBanner { nasReconnectSheet = $0 }
                    if let track = store.visualTrack {
                        HStack(spacing: max(36, geometry.size.width * 0.06)) {
                            artworkColumn(
                                track,
                                size: min(
                                    geometry.size.width * (showLyrics ? 0.38 : 0.5),
                                    max(190, geometry.size.height - 420))
                            )
                            .frame(maxWidth: .infinity)
                            if showLyrics {
                                BilingualLyricsView(track: track, large: true)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                    .transition(.opacity)
                            }
                        }.frame(maxHeight: .infinity)
                        ListeningStageTransport().padding(22).prismaGlass(24, tinted: true)
                    } else {
                        ContentUnavailableView { Label(store.t("empty"), systemImage: "music.note") }
                    }
                }.padding(.horizontal, max(32, geometry.size.width * 0.05)).padding(.top, 48).padding(.bottom, 30)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .prismaCursorLighting()
                    .animation(
                        reduceMotion || !store.preferences.microInteractions ? nil : .smooth(duration: 0.32),
                        value: showLyrics)
            }.frame(width: geometry.size.width, height: geometry.size.height).background(Color.black)
        }
        .ignoresSafeArea()
        .background(Color.black)
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
        .tint(store.artworkPalette.primary.readable(onDark: true).color)
        .onExitCommand { store.closeListeningWindow() }
        .sheet(item: $nasReconnectSheet) { retry in
            NASView(retry: retry, initialAddress: store.rememberedServer(for: retry)?.absoluteString ?? "smb://")
                .environmentObject(store)
        }
        .onChange(of: store.nasRetry?.id) { _, id in
            if nasReconnectSheet?.id != id { nasReconnectSheet = nil }
        }
    }
    private var header: some View {
        HStack {
            Button {
                store.closeListeningWindow()
            } label: {
                Label(store.t("backToLibrary"), systemImage: "arrow.down.right.and.arrow.up.left")
            }.buttonStyle(.glass)
            Spacer()
            Text("PRISMA / " + store.t("listeningStage").uppercased()).font(
                .system(size: 10, weight: .medium, design: .monospaced)
            ).tracking(2).foregroundStyle(.secondary)
            Spacer()
            SleepTimerMenu()
            Button {
                showLyrics.toggle()
            } label: {
                Label(store.t("lyrics"), systemImage: "quote.bubble")
            }.buttonStyle(.glass)
                .accessibilityValue(store.t(showLyrics ? "lyricsShown" : "off"))
        }
    }
    private func artworkColumn(_ track: Track, size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ReactiveArtwork(track: track).frame(width: size, height: size)
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Button {
                        store.openAlbum(track, revealTrack: true)
                        store.closeListeningWindow()
                    } label: {
                        Text(track.title).font(.system(size: 29, weight: .semibold, design: .rounded)).lineLimit(2)
                    }.buttonStyle(.plain).help(store.t("openAlbum"))
                    PlaybackArtistLink(track: track) { store.closeListeningWindow() }
                        .font(.title3).foregroundStyle(store.effectiveAccent)
                    Text(store.displayAlbum(track.album)).font(.callout).foregroundStyle(.secondary).lineLimit(1)
                    QualityBadge(track: track, showsFormatDetails: true)
                }
                Spacer(minLength: 12)
                FavoriteControl(track: track, size: 18)
            }.frame(width: size, alignment: .leading)
        }
    }
}

private struct ListeningStageTransport: View {
    @EnvironmentObject private var store: LibraryStore
    var body: some View {
        HStack(spacing: 28) {
            HStack(spacing: 18) {
                control("shuffle", "shuffle") { store.shuffle.toggle() }
                control("backward.end.fill", "previous") { store.next(back: true) }
                Button {
                    store.togglePlay()
                } label: {
                    PlaybackControlSymbol().font(.system(size: 25)).frame(width: 48, height: 48)
                }.buttonStyle(.glass).help(store.playbackControlLabel).accessibilityLabel(store.playbackControlLabel)
                control("forward.end.fill", "next") { store.next() }
                control(store.repeatMode == 2 ? "repeat.1" : "repeat", "repeat") {
                    store.repeatMode = (store.repeatMode + 1) % 3
                }
            }
            HStack(spacing: 10) {
                Text(clockText(store.position))
                ScrubTimeline(
                    value: Binding(get: { store.position }, set: { store.seek($0) }),
                    duration: store.current?.duration ?? 0, enabled: store.current != nil)
                Text("−" + clockText(max(0, (store.current?.duration ?? 0) - store.position)))
            }.font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
            OutputToolbarButton()
            AirPlayRouteButton().frame(width: 26, height: 26).help("AirPlay")
            PlaybackVolumeControl().frame(width: 116)
        }
    }
    private func control(_ image: String, _ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: image).font(.system(size: 16)).frame(width: 26, height: 38) }
            .buttonStyle(.plain).help(store.t(key)).accessibilityLabel(store.t(key))
            .accessibilityValue(store.transportAccessibilityValue(key))
    }
}
