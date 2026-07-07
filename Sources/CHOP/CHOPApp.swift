import SwiftUI

@main
struct CHOPApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .frame(minWidth: 900, minHeight: 600)
                .onAppear {
                    NSApp?.setActivationPolicy(.regular)
                    NSApp?.activate(ignoringOtherApps: true)
                    NSApp?.windows.first?.makeKeyAndOrderFront(nil)
                }
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Free Write") {
                    state.startWriting(mode: .freewrite)
                }
                .keyboardShortcut("n", modifiers: [.command])

                Button("New Log Entry") {
                    state.startWriting(mode: .log)
                }
                .keyboardShortcut("l", modifiers: [.command, .shift])
            }
            CommandGroup(after: .saveItem) {
                Button("Save") {
                    state.saveCurrentFile()
                }
                .keyboardShortcut("s", modifiers: [.command])
            }
        }

        Settings {
            SettingsView()
                .environmentObject(state)
        }
    }
}
