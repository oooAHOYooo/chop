import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var state: AppState
    @State private var newProjectName = ""

    var body: some View {
        ZStack(alignment: .topLeading) {
            LiquidBackground().opacity(0.4)

            VStack(alignment: .leading, spacing: 24) {
                Text("Projects").font(.system(size: 44, weight: .heavy, design: .rounded))

                HStack {
                    TextField("New project name", text: $newProjectName)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 17, design: .rounded))
                        .frame(maxWidth: 300)
                    Button("Create") {
                        let name = newProjectName.trimmingCharacters(in: .whitespaces)
                        guard !name.isEmpty else { return }
                        state.fileStore.createProject(name)
                        newProjectName = ""
                    }
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                }

                let projects = state.fileStore.listProjects()
                if projects.isEmpty {
                    Text("No projects yet.")
                        .font(.system(size: 18, design: .rounded))
                        .foregroundStyle(.secondary)
                } else {
                    List(projects, id: \.self) { project in
                        Button {
                            state.switchMode(to: .project, project: project)
                        } label: {
                            Label(project, systemImage: "square.stack.3d.up")
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                    }
                    .scrollContentBackground(.hidden)
                }
                Spacer()
            }
            .padding(28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
