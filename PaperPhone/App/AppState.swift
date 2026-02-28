import SwiftUI
import PhotosUI

@Observable
final class AppState {
    // MARK: - User Info
    var userName: String {
        didSet { UserDefaults.standard.set(userName, forKey: "userName") }
    }
    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding") }
    }

    // MARK: - Module Toggles
    var isCalendarEnabled = false
    var isContactsEnabled = false
    var isTasksEnabled = false
    var isWeatherEnabled = false
    var isMapsEnabled = false
    var isPhotosEnabled = false
    var isNotesEnabled = true
    var isPaperAppEnabled = false
    var isContactlessEnabled = false

    // MARK: - Module Data Selections
    var selectedContacts: [ContactItem] = []
    var selectedCalendarIDs: Set<String> = []
    var selectedReminderListIDs: Set<String> = []
    var selectedPhoto: UIImage?
    var selectedPaperApp: PaperAppType?

    // MARK: - Maps
    var mapOriginText: String = ""
    var mapDestinationText: String = ""

    // MARK: - Location
    let locationService = LocationService()

    // MARK: - Generated PDF
    var generatedPDFData: Data?
    var isGeneratingPDF = false

    var enabledModuleCount: Int {
        [isCalendarEnabled, isContactsEnabled, isTasksEnabled,
         isWeatherEnabled, isMapsEnabled, isPhotosEnabled,
         isNotesEnabled, isPaperAppEnabled, isContactlessEnabled]
            .filter { $0 }.count
    }

    init() {
        self.userName = UserDefaults.standard.string(forKey: "userName") ?? ""
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }

    /// Preview instance with sample data for SwiftUI previews.
    static var preview: AppState {
        let state = AppState()
        state.userName = "Maciek"
        state.hasCompletedOnboarding = true
        state.isCalendarEnabled = true
        state.isContactsEnabled = true
        state.isNotesEnabled = true
        state.isWeatherEnabled = true
        state.selectedContacts = [
            ContactItem(fullName: "John Appleseed", phoneNumber: "+1 (555) 012-3456"),
            ContactItem(fullName: "Kate Bell", phoneNumber: "+1 (555) 564-8583"),
            ContactItem(fullName: "Daniel Higgins", phoneNumber: "+1 (555) 478-7672")
        ]
        return state
    }
}
