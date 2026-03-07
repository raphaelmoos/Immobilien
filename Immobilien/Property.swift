import Foundation
import SwiftData

@Model
final class Property {
    var id: UUID
    var name: String
    var street: String
    var houseNumber: String
    var postalCode: String
    var city: String
    var propertyType: PropertyType
    var area: Double
    var purchaseDate: Date
    var purchasePrice: Double
    var notes: String
    var dateCreated: Date
    
    @Relationship(deleteRule: .cascade) var documents: [PropertyDocument]
    @Relationship(deleteRule: .cascade) var photos: [PropertyPhoto]
    @Relationship(deleteRule: .cascade) var oilLevelEntries: [OilLevelEntry]
    @Relationship(deleteRule: .cascade) var contacts: [PropertyContact]
    @Relationship(deleteRule: .cascade) var expenses: [PropertyExpense]
    @Relationship(deleteRule: .cascade) var reminders: [PropertyReminder]
    
    var fullAddress: String {
        "\(street) \(houseNumber), \(postalCode) \(city)"
    }
    
    /// Return on Investment (ROI) as a percentage
    var roi: Double {
        guard purchasePrice > 0 else { return 0 }
        
        let yearlyIncome = expenses
            .filter { $0.type == .income && $0.isRecurring }
            .reduce(0.0) { total, expense in
                guard let interval = expense.recurringInterval else { return total }
                let yearlyAmount = expense.amount * (12.0 / Double(interval.months))
                return total + yearlyAmount
            }
        
        let yearlyExpenses = expenses
            .filter { $0.type == .expense && $0.isRecurring }
            .reduce(0.0) { total, expense in
                guard let interval = expense.recurringInterval else { return total }
                let yearlyAmount = expense.amount * (12.0 / Double(interval.months))
                return total + yearlyAmount
            }
        
        let netYearlyIncome = yearlyIncome - yearlyExpenses
        return (netYearlyIncome / purchasePrice) * 100
    }
    
    init(
        name: String = "",
        street: String = "",
        houseNumber: String = "",
        postalCode: String = "",
        city: String = "",
        propertyType: PropertyType = .house,
        area: Double = 0,
        purchaseDate: Date = .now,
        purchasePrice: Double = 0,
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.street = street
        self.houseNumber = houseNumber
        self.postalCode = postalCode
        self.city = city
        self.propertyType = propertyType
        self.area = area
        self.purchaseDate = purchaseDate
        self.purchasePrice = purchasePrice
        self.notes = notes
        self.dateCreated = .now
        self.documents = []
        self.photos = []
        self.oilLevelEntries = []
        self.contacts = []
        self.expenses = []
        self.reminders = []
    }
}

enum PropertyType: String, Codable, CaseIterable, Identifiable {
    case house = "Haus"
    case apartment = "Wohnung"
    case commercial = "Gewerbe"
    case land = "Grundstück"
    case garage = "Garage"
    case other = "Sonstiges"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .house: return "house.fill"
        case .apartment: return "building.2.fill"
        case .commercial: return "storefront.fill"
        case .land: return "map.fill"
        case .garage: return "car.garage.fill" // Fallback: "rectangle.fill"
        case .other: return "questionmark.square.fill"
        }
    }
}
