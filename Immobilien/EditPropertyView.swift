import SwiftUI

struct EditPropertyView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var property: Property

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
            .navigationTitle("Immobilie bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") { save() }
                        .disabled(!isValid)
                }
            }
        }
        .onAppear { loadPropertyData() }
    }

    private func loadPropertyData() {
        name = property.name
        street = property.street
        houseNumber = property.houseNumber
        postalCode = property.postalCode
        city = property.city
        propertyType = property.propertyType
        area = property.area > 0 ? String(property.area) : ""
        purchaseDate = property.purchaseDate
        purchasePrice = property.purchasePrice > 0 ? String(property.purchasePrice) : ""
        notes = property.notes
    }

    private func save() {
        property.name = name.trimmingCharacters(in: .whitespaces)
        property.street = street.trimmingCharacters(in: .whitespaces)
        property.houseNumber = houseNumber.trimmingCharacters(in: .whitespaces)
        property.postalCode = postalCode.trimmingCharacters(in: .whitespaces)
        property.city = city.trimmingCharacters(in: .whitespaces)
        property.propertyType = propertyType
        property.area = Double(area.replacingOccurrences(of: ",", with: ".")) ?? 0
        property.purchaseDate = purchaseDate
        property.purchasePrice = Double(purchasePrice.replacingOccurrences(of: ",", with: ".")) ?? 0
        property.notes = notes
        dismiss()
    }
}

#Preview {
    @Previewable @State var property = Property(
        name: "Musterhaus", street: "Musterstraße", houseNumber: "1",
        postalCode: "12345", city: "Musterstadt", propertyType: .house,
        area: 120, purchaseDate: .now, purchasePrice: 250000, notes: ""
    )
    EditPropertyView(property: property)
}
