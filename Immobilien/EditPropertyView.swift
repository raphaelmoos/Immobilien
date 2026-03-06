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

    // MARK: - Validation (MEDIUM-03, LOW-01)

    private var isAreaValid: Bool {
        area.isEmpty || (Double(area.replacingOccurrences(of: ",", with: ".")) ?? -1) >= 0
    }

    private var isPriceValid: Bool {
        purchasePrice.isEmpty || (Double(purchasePrice.replacingOccurrences(of: ",", with: ".")) ?? -1) >= 0
    }

    // LOW-01: German postal code must be exactly 5 digits
    private var isPostalCodeValid: Bool {
        postalCode.isEmpty || postalCode.range(of: #"^\d{5}$"#, options: .regularExpression) != nil
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        isAreaValid &&
        isPriceValid &&
        isPostalCodeValid
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("Abbrechen") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Spacer()

                Text("Immobilie bearbeiten")
                    .font(.headline)

                Spacer()

                Button("Speichern") {
                    save()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!isValid)
            }
            .padding()
            .background(.bar)

            Divider()

            // Form
            ScrollView {
                VStack(spacing: 24) {
                    // Basic Info
                    GroupBox {
                        VStack(spacing: 12) {
                            LabeledContent("Bezeichnung") {
                                TextField("z.B. Ferienhaus am See", text: $name)
                                    .textFieldStyle(.roundedBorder)
                            }

                            LabeledContent("Typ") {
                                Picker("", selection: $propertyType) {
                                    ForEach(PropertyType.allCases) { type in
                                        Label(type.rawValue, systemImage: type.icon)
                                            .tag(type)
                                    }
                                }
                                .labelsHidden()
                            }
                        }
                    } label: {
                        Label("Allgemein", systemImage: "house.fill")
                            .font(.headline)
                    }

                    // Address
                    GroupBox {
                        VStack(spacing: 12) {
                            HStack(spacing: 8) {
                                LabeledContent("Straße") {
                                    TextField("Musterstraße", text: $street)
                                        .textFieldStyle(.roundedBorder)
                                }

                                LabeledContent("Nr.") {
                                    TextField("1", text: $houseNumber)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 60)
                                }
                            }

                            HStack(spacing: 8) {
                                LabeledContent("PLZ") {
                                    TextField("12345", text: $postalCode)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 80)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5)
                                                .stroke(isPostalCodeValid ? Color.clear : Color.red, lineWidth: 1)
                                        )
                                }

                                LabeledContent("Ort") {
                                    TextField("Musterstadt", text: $city)
                                        .textFieldStyle(.roundedBorder)
                                }
                            }
                        }
                    } label: {
                        Label("Adresse", systemImage: "map.fill")
                            .font(.headline)
                    }

                    // Details
                    GroupBox {
                        VStack(spacing: 12) {
                            LabeledContent("Wohnfläche (m²)") {
                                TextField("0", text: $area)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 120)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5)
                                            .stroke(isAreaValid ? Color.clear : Color.red, lineWidth: 1)
                                    )
                            }

                            LabeledContent("Kaufdatum") {
                                DatePicker("", selection: $purchaseDate, displayedComponents: .date)
                                    .labelsHidden()
                            }

                            LabeledContent("Kaufpreis (€)") {
                                TextField("0", text: $purchasePrice)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 160)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5)
                                            .stroke(isPriceValid ? Color.clear : Color.red, lineWidth: 1)
                                    )
                            }
                        }
                    } label: {
                        Label("Details", systemImage: "info.circle.fill")
                            .font(.headline)
                    }

                    // Notes
                    GroupBox {
                        TextEditor(text: $notes)
                            .frame(minHeight: 80)
                            .font(.body)
                            .scrollContentBackground(.hidden)
                    } label: {
                        Label("Notizen", systemImage: "note.text")
                            .font(.headline)
                    }
                }
                .padding()
            }
        }

        .onAppear {
            loadPropertyData()
        }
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
        // MEDIUM-05: Use String(Double) to preserve decimal precision instead of truncating to Int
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
        name: "Musterhaus",
        street: "Musterstraße",
        houseNumber: "1",
        postalCode: "12345",
        city: "Musterstadt",
        propertyType: .house,
        area: 120,
        purchaseDate: .now,
        purchasePrice: 250000,
        notes: "Beispielnotizen"
    )

    EditPropertyView(property: property)
}
