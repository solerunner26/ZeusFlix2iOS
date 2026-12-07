import SwiftUI

@main
struct ZeusFlixApp: App {
    @State private var appState = AppState()
    @State private var progressStore = ProgressStore()

    var body: some Scene {
        WindowGroup {
            RootAdaptiveShell()
                // Soft / System is a calm, warm Ivory light-mode design system
                .preferredColorScheme(.light)
                .tint(ZeusTheme.cobalt)
                .environment(appState)
                .environment(progressStore)
                .environment(\.locale, appState.language.locale)
                .fullScreenCover(item: $appState.selectedMediaForPlayer) { item in
                    VideoPlayerView(item: item)
                }
        }
    }
}

private struct RootAdaptiveShell: View {
    @Environment(AppState.self) private var appState
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        @Bindable var state = appState

        if sizeClass == .regular {
            // iPad mini (8.3" Portrait & Landscape): native sidebar + detail split navigation
            NavigationSplitView {
                List(MainTab.allCases, selection: $state.selectedTab) { tab in
                    Label(tab.titleKey, systemImage: tab.systemImage)
                        .tag(tab)
                        .font(.body.weight(.medium))
                }
                .scrollContentBackground(.hidden)
                .background(ZeusTheme.ivory)
                .navigationTitle("ZeusFlix")
            } detail: {
                tabContent(for: appState.selectedTab)
            }
            .background(ZeusTheme.ivory.ignoresSafeArea())
        } else {
            // iPhone: clean TabView with Soft / System Ivory surface
            TabView(selection: $state.selectedTab) {
                ForEach(MainTab.allCases) { tab in
                    tabContent(for: tab)
                        .tabItem {
                            Label(tab.titleKey, systemImage: tab.systemImage)
                        }
                        .tag(tab)
                }
            }
            .background(ZeusTheme.ivory.ignoresSafeArea())
        }
    }

    @ViewBuilder
    private func tabContent(for tab: MainTab) -> some View {
        switch tab {
        case .discover:
            HomeDiscoveryView()
        case .library:
            LibraryCatalogView()
        case .search:
            SearchCatalogView()
        case .settings:
            SettingsSecurityView()
        }
    }
}
