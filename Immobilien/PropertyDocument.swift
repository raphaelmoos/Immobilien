import Foundation
import SwiftData

@Model
final class PropertyDocument {
    var id: UUID
    var name: String
    var fileData: Data
    var fileExtension: String
    var category: DocumentCategory
    var dateAdded: Date
    var notes: String
    
    var property: Property?
    
    var fileSizeFormatted: String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(fileData.count))
    }
    
    var iconName: String {
        switch fileExtension.lowercased() {
        case "pdf": return "doc.fill"
        case "doc", "docx": return "doc.text.fill"
        case "xls", "xlsx": return "tablecells.fill"
        case "jpg", "jpeg", "png", "heic": return "photo.fill"
        case "txt": return "doc.plaintext.fill"
        default: return "doc.fill"
        }
    }
    
    init(
        name: String,
        fileData: Data,
        fileExtension: String,
        category: DocumentCategory = .other,
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.fileData = fileData
        self.fileExtension = fileExtension
        self.category = category
        self.dateAdded = .now
        self.notes = notes
    }
}

enum DocumentCategory: String, Codable, CaseIterable, Identifiable {
    case contract = "Vertrag"
    case invoice = "Rechnung"
    case insurance = "Versicherung"
    case tax = "Steuer"
    case maintenance = "Wartung"
    case blueprint = "Grundriss"
    case correspondence = "Korrespondenz"
    case other = "Sonstiges"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .contract: return "signature"
        case .invoice: return "eurosign.circle.fill"
        case .insurance: return "shield.checkered"
        case .tax: return "building.columns.fill"
        case .maintenance: return "wrench.and.screwdriver.fill"
        case .blueprint: return "ruler.fill"
        case .correspondence: return "envelope.fill"
        case .other: return "folder.fill"
        }
    }
}
