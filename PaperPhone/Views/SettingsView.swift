import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Your Name") {
                    TextField("First name", text: $name)
                        .textInputAutocapitalization(.words)
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    Link("Inspired by Paper Phone",
                         destination: URL(string: "https://specialprojects.studio/project/paper-phone/")!)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if !name.trimmingCharacters(in: .whitespaces).isEmpty {
                            appState.userName = name.trimmingCharacters(in: .whitespaces)
                        }
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = appState.userName
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(AppState.preview)
}
