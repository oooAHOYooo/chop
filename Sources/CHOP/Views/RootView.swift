import SwiftUI

struct RootView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        Group {
            if state.screen == .launch {
                LaunchView()
                    .transition(.opacity.combined(with: .scale(scale: 1.03)))
            } else {
                NavigationSplitView {
                    SidebarView()
                } detail: {
                    switch state.screen {
                    case .editor:
                        EditorView()
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    case .projects:
                        ProjectsView()
                            .transition(.opacity)
                    case .archive:
                        ArchiveView()
                            .transition(.opacity)
                    case .search:
                        SearchView()
                            .transition(.opacity)
                    case .settings:
                        SettingsView()
                            .transition(.opacity)
                    case .stats:
                        StatsView(appState: state)
                            .transition(.opacity)
                    case .launch:
                        LaunchView()
                    }
                }
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: state.screen)
    }
}
