import SwiftUI

struct PaperAppPickerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var selected: PaperAppType?

    var body: some View {
        NavigationStack {
            List(PaperAppType.allCases) { app in
                HStack(spacing: 14) {
                    Image(systemName: app.iconName)
                        .font(.title2)
                        .frame(width: 32)
                        .foregroundStyle(.primary)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.rawValue)
                            .font(.body)
                            .fontWeight(.medium)
                        Text(app.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if selected == app {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selected = app
                }
            }
            .navigationTitle("Paper Apps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        appState.selectedPaperApp = selected
                        dismiss()
                    }
                }
            }
            .onAppear {
                selected = appState.selectedPaperApp
            }
        }
    }
}

#Preview {
    PaperAppPickerView()
        .environment(AppState.preview)
}
