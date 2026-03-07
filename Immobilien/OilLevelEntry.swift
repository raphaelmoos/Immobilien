import Foundation
import SwiftData

@Model
final class OilLevelEntry {
    var id: UUID
    var date: Date
    var levelInLiters: Double
    var tankCapacity: Double
    var levelInCm: Double // Ölstand in Zentimetern
    var tankHeightInCm: Double // Tankhöhe in Zentimetern
    var tankWidthInCm: Double // Tankbreite in Zentimetern
    var tankLengthInCm: Double // Tanklänge in Zentimetern
    var notes: String
    var wasRefilled: Bool
    var refilledAmount: Double
    
    var property: Property?
    
    var fillPercentage: Double {
        guard tankCapacity > 0 else { return 0 }
        return min((levelInLiters / tankCapacity) * 100, 100)
    }
    
    var fillColor: String {
        switch fillPercentage {
        case 0..<20: return "red"
        case 20..<40: return "orange"
        case 40..<70: return "yellow"
        default: return "green"
        }
    }
    
    // Berechnet Liter aus cm basierend auf Tank-Dimensionen
    static func calculateLitersFromCm(
        heightInCm: Double,
        tankLength: Double,
        tankWidth: Double,
        tankHeight: Double
    ) -> Double {
        // Volumen = Länge × Breite × Füllhöhe (in cm³)
        let volumeInCm3 = tankLength * tankWidth * heightInCm
        // Umrechnung von cm³ in Liter (1 Liter = 1000 cm³)
        return volumeInCm3 / 1000.0
    }
    
    // Berechnet die maximale Tankkapazität in Litern
    static func calculateTankCapacity(
        length: Double,
        width: Double,
        height: Double
    ) -> Double {
        let volumeInCm3 = length * width * height
        return volumeInCm3 / 1000.0
    }
    
    init(
        date: Date = .now,
        levelInCm: Double = 0,
        tankLengthInCm: Double = 200,
        tankWidthInCm: Double = 100,
        tankHeightInCm: Double = 150,
        notes: String = "",
        wasRefilled: Bool = false,
        refilledAmount: Double = 0
    ) {
        self.id = UUID()
        self.date = date
        self.levelInCm = levelInCm
        self.tankLengthInCm = tankLengthInCm
        self.tankWidthInCm = tankWidthInCm
        self.tankHeightInCm = tankHeightInCm
        self.notes = notes
        self.wasRefilled = wasRefilled
        self.refilledAmount = refilledAmount
        
        // Berechne Liter aus cm
        self.levelInLiters = Self.calculateLitersFromCm(
            heightInCm: levelInCm,
            tankLength: tankLengthInCm,
            tankWidth: tankWidthInCm,
            tankHeight: tankHeightInCm
        )
        self.tankCapacity = Self.calculateTankCapacity(
            length: tankLengthInCm,
            width: tankWidthInCm,
            height: tankHeightInCm
        )
    }
    
    /// Static factory for direct liter input. Derives cm dimensions from a cubic tank approximation.
    static func make(
        date: Date,
        levelInLiters: Double,
        tankCapacity: Double,
        notes: String = "",
        wasRefilled: Bool = false,
        refilledAmount: Double = 0
    ) -> OilLevelEntry {
        let volumeInCm3 = tankCapacity * 1000.0
        let sideLength = pow(volumeInCm3, 1.0 / 3.0)
        let fillPercentage = tankCapacity > 0 ? levelInLiters / tankCapacity : 0
        let levelInCm = sideLength * fillPercentage
        return OilLevelEntry(
            date: date,
            levelInCm: levelInCm,
            tankLengthInCm: sideLength,
            tankWidthInCm: sideLength,
            tankHeightInCm: sideLength,
            notes: notes,
            wasRefilled: wasRefilled,
            refilledAmount: refilledAmount
        )
    }
}
