import Foundation
import SwiftData

/// Represents a reminder or appointment for a property
@Model
final class PropertyReminder {
    var id: UUID
    var title: String
    var dueDate: Date
    var category: ReminderCategory
    var priority: ReminderPriority
    var isCompleted: Bool
    var completedDate: Date?
    var notes: String
    var isRecurring: Bool
    var recurringInterval: RecurringInterval?
    var notificationEnabled: Bool
    var notificationIdentifier: String? // For canceling notifications
    
    var property: Property?
    
    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }
    
    var isDueSoon: Bool {
        guard !isCompleted else { return false }
        let daysUntilDue = Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
        return daysUntilDue <= 7 && daysUntilDue >= 0
    }
    
    var statusText: String {
        if isCompleted {
            return "Erledigt"
        } else if isOverdue {
            return "Überfällig"
        } else if isDueSoon {
            return "Bald fällig"
        } else {
            return "Geplant"
        }
    }
    
    init(
        title: String,
        dueDate: Date,
        category: ReminderCategory = .other,
        priority: ReminderPriority = .medium,
        notes: String = "",
        isRecurring: Bool = false,
        recurringInterval: RecurringInterval? = nil,
        notificationEnabled: Bool = true
    ) {
        self.id = UUID()
        self.title = title
        self.dueDate = dueDate
        self.category = category
        self.priority = priority
        self.isCompleted = false
        self.notes = notes
        self.isRecurring = isRecurring
        self.recurringInterval = recurringInterval
        self.notificationEnabled = notificationEnabled
    }
}

enum ReminderCategory: String, Codable, CaseIterable, Identifiable {
    case maintenance = "Wartung"
    case repair = "Reparatur"
    case inspection = "Inspektion"
    case insurance = "Versicherung"
    case contract = "Vertrag"
    case rent = "Miete"
    case tax = "Steuer"
    case chimneySweep = "Schornsteinfeger"
    case heatingService = "Heizungswartung"
    case gardenWork = "Gartenarbeit"
    case cleaning = "Reinigung"
    case other = "Sonstiges"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .maintenance: return "wrench.and.screwdriver.fill"
        case .repair: return "hammer.fill"
        case .inspection: return "checkmark.seal.fill"
        case .insurance: return "shield.checkered"
        case .contract: return "doc.text.fill"
        case .rent: return "eurosign.circle.fill"
        case .tax: return "building.columns.fill"
        case .chimneySweep: return "flame.fill"
        case .heatingService: return "flame.circle.fill"
        case .gardenWork: return "leaf.fill"
        case .cleaning: return "sparkles"
        case .other: return "bell.fill"
        }
    }
    
    var color: String {
        switch self {
        case .maintenance, .heatingService: return "orange"
        case .repair: return "red"
        case .inspection, .chimneySweep: return "blue"
        case .insurance, .contract: return "purple"
        case .rent, .tax: return "green"
        case .gardenWork: return "mint"
        case .cleaning: return "cyan"
        case .other: return "gray"
        }
    }
}

enum ReminderPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Niedrig"
    case medium = "Mittel"
    case high = "Hoch"
    case urgent = "Dringend"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .low: return "arrow.down.circle.fill"
        case .medium: return "minus.circle.fill"
        case .high: return "arrow.up.circle.fill"
        case .urgent: return "exclamationmark.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "blue"
        case .high: return "orange"
        case .urgent: return "red"
        }
    }
}
