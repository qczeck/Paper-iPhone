import SwiftUI

struct MapInputView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var origin = ""
    @State private var destination = ""

    var body: some View {
        @Bindable var state = appState

        NavigationStack {
            Form {
                Section {
                    TextField("Starting point (e.g. Home)", text: $origin)
                    TextField("Destination", text: $destination)
                } header: {
                    Text("Enter your route")
                } footer: {
                    Text("A map with directions from A to B will be printed on your paper phone.")
                }
            }
            .navigationTitle("Maps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        appState.mapOriginText = origin
                        appState.mapDestinationText = destination
                        dismiss()
                    }
                    .disabled(origin.isEmpty || destination.isEmpty)
                }
            }
            .onAppear {
                origin = appState.mapOriginText
                destination = appState.mapDestinationText
            }
        }
    }
}

#Preview {
    MapInputView()
        .environment(AppState.preview)
}
