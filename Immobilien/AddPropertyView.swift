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

                Text("Neue Immobilie")
                    .font(.headline)

                Spacer()

                Button("Hinzufügen") {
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
