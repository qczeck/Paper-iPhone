import SwiftUI
import EventKit

struct CalendarPickerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var calendars: [(id: String, title: String, color: CGColor)] = []
    @State private var selectedIDs: Set<String> = []
    @State private var permissionDenied = false

    var body: some View {
        NavigationStack {
            Group {
                if permissionDenied {
                    ContentUnavailableView(
                        "No Access",
                        systemImage: "calendar.badge.exclamationmark",
                        description: Text("Allow access to Calendar in Settings to include events on your paper phone.")
                    )
                } else if calendars.isEmpty {
                    ProgressView("Loading calendars...")
                } else {
                    List(calendars, id: \.id) { cal in
                        HStack {
                            Circle()
                                .fill(Color(cgColor: cal.color))
                                .frame(width: 12, height: 12)
                            Text(cal.title)
                            Spacer()
                            if selectedIDs.contains(cal.id) {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedIDs.contains(cal.id) {
                                selectedIDs.remove(cal.id)
                            } else {
                                selectedIDs.insert(cal.id)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Calendars")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        appState.selectedCalendarIDs = selectedIDs
                        dismiss()
                    }
                }
            }
            .task {
                await loadCalendars()
            }
            .onAppear {
                selectedIDs = appState.selectedCalendarIDs
            }
        }
    }

    private func loadCalendars() async {
        let store = EKEventStore()
        do {
            let granted = try await store.requestFullAccessToEvents()
            guard granted else {
                permissionDenied = true
                return
            }
            let ekCalendars = store.calendars(for: .event)
            await MainActor.run {
                calendars = ekCalendars.map { (id: $0.calendarIdentifier, title: $0.title, color: $0.cgColor) }
                if selectedIDs.isEmpty {
                    selectedIDs = Set(calendars.map(\.id))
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
    CalendarPickerView()
        .environment(AppState.preview)
}
