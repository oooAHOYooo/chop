import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var state: AppState
    @State private var showingProjectPicker = false

    var body: some View {
        List {
            Section("Write") {
                Button {
                    state.returnToLaunch()
                } label: {
                    Label("Today", systemImage: "sun.max")
                }

                Button {
                    if let project = state.currentProject ?? state.fileStore.listProjects().first {
                        state.switchMode(to: .project, project: project)
                    } else {
                        showingProjectPicker = true
                    }
                } label: {
                    Label("Project", systemImage: WritingMode.project.icon)
                }

                Button {
                    state.switchMode(to: .log)
                } label: {
                    Label("Log", systemImage: WritingMode.log.icon)
                }

                Button {
                    state.switchMode(to: .freewrite)
                } label: {
                    Label("Free Write", systemImage: WritingMode.freewrite.icon)
                }
            }

            Section("Library") {
                Button { state.screen = .projects } label: {
                    Label("Projects", systemImage: "folder")
                }
                Button { state.screen = .archive } label: {
                    Label("Archive", systemImage: "archivebox")
                }
                Button { state.screen = .search } label: {
                    Label("Search", systemImage: "magnifyingglass")
                }
                Button { state.screen = .stats } label: {
                    Label("Stats", systemImage: "chart.bar.xaxis")
                }
            }

            Section {
                Button { state.screen = .settings } label: {
                    Label("Settings", systemImage: "gearshape")
                }
            }
        }
        .font(.system(size: 17, weight: .semibold, design: .rounded))
        .buttonStyle(.plain)
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
        .background(.ultraThinMaterial)
        .navigationSplitViewColumnWidth(min: 180, ideal: 200)
        .sheet(isPresented: $showingProjectPicker) {
            ProjectPickerView { project in
                showingProjectPicker = false
                state.switchMode(to: .project, project: project)
            }
        }
    }
}
