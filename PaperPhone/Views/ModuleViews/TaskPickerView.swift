import SwiftUI
import EventKit

struct TaskPickerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var reminderLists: [(id: String, title: String)] = []
    @State private var selectedIDs: Set<String> = []
    @State private var permissionDenied = false

    var body: some View {
        NavigationStack {
            Group {
                if permissionDenied {
                    ContentUnavailableView(
                        "No Access",
                        systemImage: "checklist",
                        description: Text("Allow access to Reminders in Settings to include tasks on your paper phone.")
                    )
                } else if reminderLists.isEmpty {
                    ProgressView("Loading reminders...")
                } else {
                    List(reminderLists, id: \.id) { list in
                        HStack {
                            Text(list.title)
                            Spacer()
                            if selectedIDs.contains(list.id) {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedIDs.contains(list.id) {
                                selectedIDs.remove(list.id)
                            } else {
                                selectedIDs.insert(list.id)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Reminder Lists")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        appState.selectedReminderListIDs = selectedIDs
                        dismiss()
                    }
                }
            }
            .task {
                await loadReminderLists()
            }
            .onAppear {
                selectedIDs = appState.selectedReminderListIDs
            }
        }
    }

    private func loadReminderLists() async {
        let store = EKEventStore()
        do {
            let granted = try await store.requestFullAccessToReminders()
            guard granted else {
                permissionDenied = true
                return
            }
            let ekCalendars = store.calendars(for: .reminder)
            await MainActor.run {
                reminderLists = ekCalendars.map { (id: $0.calendarIdentifier, title: $0.title) }
                if selectedIDs.isEmpty {
                    selectedIDs = Set(reminderLists.map(\.id))
                }
            }
        } catch {
            await MainActor.run {
                permissionDenied = true
            }
        }
    }
}

#Preview {
    TaskPickerView()
        .environment(AppState.preview)
}
