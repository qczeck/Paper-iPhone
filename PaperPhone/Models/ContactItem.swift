import Foundation

struct ContactItem: Identifiable, Hashable, Codable {
    let id: String
    let fullName: String
    let phoneNumber: String

    init(id: String = UUID().uuidString, fullName: String, phoneNumber: String) {
        self.id = id
        self.fullName = fullName
        self.phoneNumber = phoneNumber
    }
}
