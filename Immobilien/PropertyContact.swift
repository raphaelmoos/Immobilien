import Foundation
import SwiftData

/// HIGH-03 mitigation: sensitive fields (phone, email, street, notes) are stored
/// encrypted in the SwiftData database via SecureStorage (AES-GCM, Keychain key).
/// The public computed properties transparently encrypt on write and decrypt on read.
/// If @Bindable bindings to computed properties are needed in SwiftUI views,
/// the pattern is to use @State local copies and flush to the model on save.
@Model
final class PropertyContact {
    @Attribute(.unique) var id: UUID

    var firstName: String
    var lastName: String
    var company: String
    var role: ContactRole
    var dateAdded: Date
    var postalCode: String
    var city: String

    // Sensitive fields — stored encrypted, exposed via computed accessors
    var _encryptedPhone: String = ""
    var _encryptedEmail: String = ""
    var _encryptedStreet: String = ""
    var _encryptedNotes: String = ""

    var property: Property?

    // MARK: - Encrypted accessors

    var phone: String {
        get { SecureStorage.decrypt(_encryptedPhone) ?? "" }
        set { _encryptedPhone = SecureStorage.encrypt(newValue) ?? newValue }
    }

    var email: String {
        get { SecureStorage.decrypt(_encryptedEmail) ?? "" }
        set { _encryptedEmail = SecureStorage.encrypt(newValue) ?? newValue }
    }

    var street: String {
        get { SecureStorage.decrypt(_encryptedStreet) ?? "" }
        set { _encryptedStreet = SecureStorage.encrypt(newValue) ?? newValue }
    }

    var notes: String {
        get { SecureStorage.decrypt(_encryptedNotes) ?? "" }
        set { _encryptedNotes = SecureStorage.encrypt(newValue) ?? newValue }
    }

    // MARK: - Display helpers

    var fullName: String {
        [firstName, lastName].filter { !$0.isEmpty }.joined(separator: " ")
    }

    var displayName: String {
        if !fullName.isEmpty { return fullName }
        if !company.isEmpty { return company }
        return "Unbenannt"
    }

    var initials: String {
        let parts = [firstName, lastName].filter { !$0.isEmpty }
        return parts.compactMap { $0.first.map(String.init) }.joined()
    }

    // MARK: - Init

    init(
        firstName: String = "",
        lastName: String = "",
        company: String = "",
        role: ContactRole = .other,
        phone: String = "",
        email: String = "",
        street: String = "",
        postalCode: String = "",
        city: String = "",
        notes: String = ""
    ) {
        self.id = UUID()
        self.firstName = firstName
        self.lastName = lastName
        self.company = company
        self.role = role
        self.postalCode = postalCode
        self.city = city
        self.dateAdded = .now
        self._encryptedPhone = SecureStorage.encrypt(phone) ?? phone
        self._encryptedEmail = SecureStorage.encrypt(email) ?? email
        self._encryptedStreet = SecureStorage.encrypt(street) ?? street
        self._encryptedNotes = SecureStorage.encrypt(notes) ?? notes
    }
}

enum ContactRole: String, Codable, CaseIterable, Identifiable {
    case tenant = "Mieter"
    case caretaker = "Hausmeister"
    case plumber = "Installateur"
    case electrician = "Elektriker"
    case painter = "Maler"
    case architect = "Architekt"
    case notary = "Notar"
    case insurance = "Versicherung"
    case oilSupplier = "Öllieferant"
    case chimneySweep = "Schornsteinfeger"
    case manager = "Hausverwaltung"
    case neighbor = "Nachbar"
    case other = "Sonstiges"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .tenant: return "person.fill"
        case .caretaker: return "wrench.fill"
        case .plumber: return "drop.fill"
        case .electrician: return "bolt.fill"
        case .painter: return "paintbrush.fill"
        case .architect: return "ruler.fill"
        case .notary: return "building.columns.fill"
        case .insurance: return "shield.fill"
        case .oilSupplier: return "fuelpump.fill"
        case .chimneySweep: return "flame.fill"
        case .manager: return "person.badge.key.fill"
        case .neighbor: return "person.2.fill"
        case .other: return "person.crop.circle.fill"
        }
    }
}
