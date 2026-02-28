import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState

    @State private var showingSettings = false
    @State private var showingPreview = false
    @State private var showingContactPicker = false
    @State private var showingCalendarPicker = false
    @State private var showingTaskPicker = false
    @State private var showingMapInput = false
    @State private var showingPhotoPicker = false
    @State private var showingPaperAppPicker = false

    var body: some View {
        @Bindable var state = appState

        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    headerSection

                    modulesGrid

                    generateButton
                }
                .padding()
            }
            .navigationTitle("Paper Phone")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingPreview) {
                PreviewView()
            }
            .sheet(isPresented: $showingContactPicker) {
                ContactPickerView()
            }
            .sheet(isPresented: $showingCalendarPicker) {
                CalendarPickerView()
            }
            .sheet(isPresented: $showingTaskPicker) {
                TaskPickerView()
            }
            .sheet(isPresented: $showingMapInput) {
                MapInputView()
            }
            .sheet(isPresented: $showingPhotoPicker) {
                PhotoPickerView()
            }
            .sheet(isPresented: $showingPaperAppPicker) {
                PaperAppPickerView()
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text(formattedDate)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Choose what to include on your paper phone today.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
    }

    private var modulesGrid: some View {
        @Bindable var state = appState

        return VStack(spacing: 28) {
            HStack {
                ModuleCard(title: "Contacts", icon: "person.2", isEnabled: $state.isContactsEnabled) {
                    showingContactPicker = true
                }
                Spacer()
                ModuleCard(title: "Calendar", icon: "calendar", isEnabled: $state.isCalendarEnabled) {
                    showingCalendarPicker = true
                }
                Spacer()
                ModuleCard(title: "Tasks", icon: "checklist", isEnabled: $state.isTasksEnabled) {
                    showingTaskPicker = true
                }
            }
            HStack {
                ModuleCard(title: "Weather", icon: "cloud.sun", isEnabled: $state.isWeatherEnabled) {
                    appState.locationService.requestPermission()
                }
                Spacer()
                ModuleCard(title: "Maps", icon: "map", isEnabled: $state.isMapsEnabled) {
                    showingMapInput = true
                }
                Spacer()
                ModuleCard(title: "Photos", icon: "photo", isEnabled: $state.isPhotosEnabled) {
                    showingPhotoPicker = true
                }
            }
            HStack {
                ModuleCard(title: "Notes", icon: "note.text", isEnabled: $state.isNotesEnabled)
                Spacer()
                ModuleCard(title: "Paper App", icon: "scissors", isEnabled: $state.isPaperAppEnabled) {
                    showingPaperAppPicker = true
                }
                Spacer()
                ModuleCard(title: "Card Slot", icon: "creditcard", isEnabled: $state.isContactlessEnabled)
            }
        }
        .padding(.horizontal, 16)
    }

    private var generateButton: some View {
        Button {
            showingPreview = true
        } label: {
            Label("Generate Paper Phone", systemImage: "printer")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.primary)
                .foregroundStyle(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(appState.enabledModuleCount == 0)
        .opacity(appState.enabledModuleCount == 0 ? 0.4 : 1)
        .padding(.top, 8)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        return formatter.string(from: Date())
    }
}

#Preview {
    HomeView()
        .environment(AppState.preview)
}
