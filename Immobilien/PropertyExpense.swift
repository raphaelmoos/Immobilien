import Foundation
import SwiftData

/// Represents a financial expense or income related to a property
@Model
final class PropertyExpense {
    var id: UUID
    var name: String
    var amount: Double
    var date: Date
    var category: ExpenseCategory
    var type: ExpenseType // Ausgabe oder Einnahme
    var isRecurring: Bool
    var recurringInterval: RecurringInterval?
    var notes: String
    var receiptData: Data? // Optional: Beleg als Bild/PDF
    
    var property: Property?
    
    /// Formatted amount with EUR currency
    var formattedAmount: String {
        let sign = type == .income ? "+" : "-"
        return sign + amount.formatted(.currency(code: "EUR").locale(Locale(identifier: "de_DE")))
    }
    
    init(
        name: String,
        amount: Double,
        date: Date = .now,
        category: ExpenseCategory,
        type: ExpenseType = .expense,
        isRecurring: Bool = false,
        recurringInterval: RecurringInterval? = nil,
        notes: String = "",
        receiptData: Data? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.amount = amount
        self.date = date
        self.category = category
        self.type = type
        self.isRecurring = isRecurring
        self.recurringInterval = recurringInterval
        self.notes = notes
        self.receiptData = receiptData
    }
}

enum ExpenseType: String, Codable, CaseIterable {
    case expense = "Ausgabe"
    case income = "Einnahme"
}

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    // Ausgaben
    case propertyTax = "Grundsteuer"
    case insurance = "Versicherung"
    case utilities = "Nebenkosten"
    case maintenance = "Instandhaltung"
    case repair = "Reparatur"
    case heating = "Heizung"
    case electricity = "Strom"
    case water = "Wasser"
    case waste = "Müllabfuhr"
    case cleaning = "Reinigung"
    case garden = "Garten"
    case management = "Hausverwaltung"
    case mortgage = "Hypothek"
    
    // Einnahmen
    case rent = "Mieteinnahme"
    case deposit = "Kaution"
    case other = "Sonstiges"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .propertyTax: return "building.columns.fill"
        case .insurance: return "shield.checkered"
        case .utilities: return "house.fill"
        case .maintenance: return "wrench.and.screwdriver.fill"
        case .repair: return "hammer.fill"
        case .heating: return "flame.fill"
        case .electricity: return "bolt.fill"
        case .water: return "drop.fill"
        case .waste: return "trash.fill"
        case .cleaning: return "sparkles"
        case .garden: return "leaf.fill"
        case .management: return "person.badge.key.fill"
        case .mortgage: return "banknote.fill"
        case .rent: return "eurosign.circle.fill"
        case .deposit: return "lock.fill"
        case .other: return "dollarsign.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .propertyTax, .insurance, .mortgage: return "red"
        case .utilities, .heating, .electricity, .water, .waste: return "orange"
        case .maintenance, .repair: return "yellow"
        case .cleaning, .garden, .management: return "blue"
        case .rent, .deposit: return "green"
        case .other: return "gray"
        }
    }
}

import SwiftUI

extension ExpenseCategory {
    var swiftUIColor: Color {
        switch color {
        case "red": return .red
        case "orange": return .orange
        case "yellow": return .yellow
        case "green": return .green
        case "blue": return .blue
        case "purple": return .purple
        case "mint": return .mint
        case "cyan": return .cyan
        default: return .gray
        }
    }
}

enum RecurringInterval: String, Codable, CaseIterable, Identifiable {
    case monthly = "Monatlich"
    case quarterly = "Vierteljährlich"
    case halfYearly = "Halbjährlich"
    case yearly = "Jährlich"
    
    var id: String { rawValue }
    
    var months: Int {
        switch self {
        case .monthly: return 1
        case .quarterly: return 3
        case .halfYearly: return 6
        case .yearly: return 12
        }
    }
}
