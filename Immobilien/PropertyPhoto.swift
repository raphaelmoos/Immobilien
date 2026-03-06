import Foundation
import SwiftData

@Model
final class PropertyPhoto {
    var id: UUID
    var imageData: Data
    var caption: String
    var category: PhotoCategory
    var dateAdded: Date
    
    var property: Property?
    
    init(
        imageData: Data,
        caption: String = "",
        category: PhotoCategory = .general
    ) {
        self.id = UUID()
        self.imageData = imageData
        self.caption = caption
        self.category = category
        self.dateAdded = .now
    }
}

enum PhotoCategory: String, Codable, CaseIterable, Identifiable {
    case general = "Allgemein"
    case exterior = "Außenansicht"
    case interior = "Innenansicht"
    case damage = "Schäden"
    case renovation = "Renovierung"
    case garden = "Garten"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .general: return "photo.fill"
        case .exterior: return "house.fill"
        case .interior: return "sofa.fill"
        case .damage: return "exclamationmark.triangle.fill"
        case .renovation: return "paintbrush.fill"
        case .garden: return "leaf.fill"
        }
    }
}
