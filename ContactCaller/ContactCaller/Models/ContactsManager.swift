import Foundation
import Contacts
import UIKit

struct SimpleContact: Identifiable {
    let id = UUID()
    let firstName: String
    let lastName: String
    let phoneNumber: String
    let thumbnailImageData: Data?

    var fullName: String {
        "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
    }

    var initials: String {
        let first = firstName.first.map(String.init) ?? ""
        let last = lastName.first.map(String.init) ?? ""
        let result = "\(first)\(last)"
        return result.isEmpty ? "?" : result
    }
}

class ContactsManager: ObservableObject {
    @Published var contacts: [SimpleContact] = []
    @Published var authorizationStatus: CNAuthorizationStatus = .notDetermined
    @Published var errorMessage: String?

    static func currentStatus() -> CNAuthorizationStatus {
        CNContactStore.authorizationStatus(for: .contacts)
    }

    func requestAccess() {
        let store = CNContactStore()
        store.requestAccess(for: .contacts) { [weak self] granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.authorizationStatus = CNContactStore.authorizationStatus(for: .contacts)
                if granted {
                    self?.fetchRandomContacts()
                }
            }
        }
    }

    func fetchRandomContacts() {
        let store = CNContactStore()
        let keysToFetch: [CNKeyDescriptor] = [
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactThumbnailImageDataKey as CNKeyDescriptor
        ]

        let request = CNContactFetchRequest(keysToFetch: keysToFetch)
        var allContacts: [SimpleContact] = []

        do {
            try store.enumerateContacts(with: request) { cnContact, _ in
                guard let phone = cnContact.phoneNumbers.first?.value.stringValue else { return }
                let contact = SimpleContact(
                    firstName: cnContact.givenName,
                    lastName: cnContact.familyName,
                    phoneNumber: phone,
                    thumbnailImageData: cnContact.thumbnailImageData
                )
                allContacts.append(contact)
            }

            let selected = Array(allContacts.shuffled().prefix(5))
            DispatchQueue.main.async {
                self.contacts = selected
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func call(_ contact: SimpleContact) {
        let cleaned = contact.phoneNumber
            .components(separatedBy: CharacterSet.decimalDigits.inverted)
            .joined()
        guard let url = URL(string: "tel://\(cleaned)") else { return }
        UIApplication.shared.open(url)
    }
}
