import SwiftUI

struct ProjectPickerView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) var dismiss
    let onChoose: (String) -> Void

    @State private var newProjectName = ""

    var body: some View {
        ZStack {
            LiquidBackground()

            VStack(alignment: .leading, spacing: 18) {
                Text("Choose a Project").font(.system(size: 30, weight: .heavy, design: .rounded))

                let projects = state.fileStore.listProjects()
                if projects.isEmpty {
                    Text("No projects yet. Create your first one below.")
                        .font(.system(size: 17, design: .rounded))
                        .foregroundStyle(.secondary)
                } else {
                    List(projects, id: \.self) { project in
                        Button(project) { onChoose(project) }
                            .buttonStyle(.plain)
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                    }
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 160)
                }

                Divider()

                HStack {
                    TextField("New project name", text: $newProjectName)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 17, design: .rounded))
                    Button("Create") {
                        let name = newProjectName.trimmingCharacters(in: .whitespaces)
                        guard !name.isEmpty else { return }
                        state.fileStore.createProject(name)
                        onChoose(name)
                    }
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .disabled(newProjectName.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                HStack {
                    Spacer()
                    Button("Cancel") { dismiss() }
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                }
            }
            .padding(28)
        }
        .frame(width: 460)
    }
}
