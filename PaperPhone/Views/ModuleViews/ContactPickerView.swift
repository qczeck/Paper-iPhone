import SwiftUI
import Contacts

struct ContactPickerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var deviceContacts: [ContactItem] = []
    @State private var selectedIDs: Set<String> = []
    @State private var permissionDenied = false

    var body: some View {
        NavigationStack {
            Group {
                if permissionDenied {
                    ContentUnavailableView(
                        "No Access",
                        systemImage: "person.crop.circle.badge.xmark",
                        description: Text("Allow access to Contacts in Settings to select contacts for your paper phone.")
                    )
                } else if deviceContacts.isEmpty {
                    ContentUnavailableView(
                        "No Contacts",
                        systemImage: "person.2",
                        description: Text("No contacts found on this device.")
                    )
                } else {
                    List(filteredContacts) { contact in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(contact.fullName)
                                    .font(.body)
                                Text(contact.phoneNumber)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if selectedIDs.contains(contact.id) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedIDs.contains(contact.id) {
                                selectedIDs.remove(contact.id)
                            } else {
                                selectedIDs.insert(contact.id)
                            }
                        }
                    }
                    .searchable(text: $searchText, prompt: "Search contacts")
                }
            }
            .navigationTitle("Select Contacts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        appState.selectedContacts = deviceContacts.filter { selectedIDs.contains($0.id) }
                        dismiss()
                    }
                }
            }
            .task {
                await loadContacts()
            }
            .onAppear {
                selectedIDs = Set(appState.selectedContacts.map(\.id))
            }
        }
    }

    private var filteredContacts: [ContactItem] {
        if searchText.isEmpty { return deviceContacts }
        return deviceContacts.filter {
            $0.fullName.localizedCaseInsensitiveContains(searchText) ||
            $0.phoneNumber.contains(searchText)
        }
    }

    private func loadContacts() async {
        let store = CNContactStore()
        do {
            let authorized = try await store.requestAccess(for: .contacts)
            guard authorized else {
                permissionDenied = true
                return
            }
            let keysToFetch: [CNKeyDescriptor] = [
                CNContactGivenNameKey as CNKeyDescriptor,
                CNContactFamilyNameKey as CNKeyDescriptor,
                CNContactPhoneNumbersKey as CNKeyDescriptor,
                CNContactIdentifierKey as CNKeyDescriptor
            ]
            let request = CNContactFetchRequest(keysToFetch: keysToFetch)
            request.sortOrder = .givenName
            var contacts: [ContactItem] = []
            try store.enumerateContacts(with: request) { contact, _ in
                guard let phone = contact.phoneNumbers.first else { return }
                let name = "\(contact.givenName) \(contact.familyName)".trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty else { return }
                contacts.append(ContactItem(
                    id: contact.identifier,
                    fullName: name,
                    phoneNumber: phone.value.stringValue
                ))
            }
            await MainActor.run {
                deviceContacts = contacts
            }
        } catch {
            await MainActor.run {
                permissionDenied = true
            }
        }
    }
}

#Preview("With Contacts") {
    ContactPickerView()
        .environment(AppState.preview)
}

#Preview("Empty") {
    ContactPickerView()
        .environment(AppState())
}
