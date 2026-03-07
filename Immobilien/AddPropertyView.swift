import SwiftUI

struct AddPropertyView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var street = ""
    @State private var houseNumber = ""
    @State private var postalCode = ""
    @State private var city = ""
    @State private var propertyType: PropertyType = .house
    @State private var area: String = ""
    @State private var purchaseDate = Date.now
    @State private var purchasePrice: String = ""
    @State private var notes = ""

    var onSave: (Property) -> Void

    private var isAreaValid: Bool {
        area.isEmpty || (Double(area.replacingOccurrences(of: ",", with: ".")) ?? -1) >= 0
    }
    private var isPriceValid: Bool {
        purchasePrice.isEmpty || (Double(purchasePrice.replacingOccurrences(of: ",", with: ".")) ?? -1) >= 0
    }
    private var isPostalCodeValid: Bool {
        postalCode.isEmpty || postalCode.range(of: #"^\d{5}$"#, options: .regularExpression) != nil
    }
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        isAreaValid && isPriceValid && isPostalCodeValid
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                PropertyFormFields(
                    name: $name, street: $street, houseNumber: $houseNumber,
                    postalCode: $postalCode, city: $city, propertyType: $propertyType,
                    area: $area, purchaseDate: $purchaseDate, purchasePrice: $purchasePrice,
                    notes: $notes,
                    isPostalCodeValid: isPostalCodeValid,
                    isAreaValid: isAreaValid,
                    isPriceValid: isPriceValid
                )
            }
            .navigationTitle("Neue Immobilie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Hinzufügen") { save() }
                        .disabled(!isValid)
                }
            }
        }
    }

    private func save() {
        let property = Property(
            name: name.trimmingCharacters(in: .whitespaces),
            street: street.trimmingCharacters(in: .whitespaces),
            houseNumber: houseNumber.trimmingCharacters(in: .whitespaces),
            postalCode: postalCode.trimmingCharacters(in: .whitespaces),
            city: city.trimmingCharacters(in: .whitespaces),
            propertyType: propertyType,
            area: Double(area.replacingOccurrences(of: ",", with: ".")) ?? 0,
            purchaseDate: purchaseDate,
            purchasePrice: Double(purchasePrice.replacingOccurrences(of: ",", with: ".")) ?? 0,
            notes: notes
        )
        onSave(property)
        dismiss()
    }
}

#Preview {
    AddPropertyView { _ in }
}
