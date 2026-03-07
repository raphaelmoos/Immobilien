import SwiftUI

/// Gemeinsamer Formularinhalt für AddPropertyView und EditPropertyView.
struct PropertyFormFields: View {
    @Binding var name: String
    @Binding var street: String
    @Binding var houseNumber: String
    @Binding var postalCode: String
    @Binding var city: String
    @Binding var propertyType: PropertyType
    @Binding var area: String
    @Binding var purchaseDate: Date
    @Binding var purchasePrice: String
    @Binding var notes: String

    let isPostalCodeValid: Bool
    let isAreaValid: Bool
    let isPriceValid: Bool

    var body: some View {
        VStack(spacing: 24) {
            GroupBox {
                VStack(spacing: 12) {
                    LabeledContent("Bezeichnung") {
                        TextField("z.B. Ferienhaus am See", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }
                    LabeledContent("Typ") {
                        Picker("", selection: $propertyType) {
                            ForEach(PropertyType.allCases) { type in
                                Label(type.rawValue, systemImage: type.icon).tag(type)
                            }
                        }
                        .labelsHidden()
                    }
                }
            } label: {
                Label("Allgemein", systemImage: "house.fill").font(.headline)
            }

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
                Label("Adresse", systemImage: "map.fill").font(.headline)
            }

            GroupBox {
                VStack(spacing: 12) {
                    LabeledContent("Wohnfläche (m²)") {
                        TextField("0", text: $area)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 120)
                            .keyboardType(.decimalPad)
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
                            .keyboardType(.decimalPad)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(isPriceValid ? Color.clear : Color.red, lineWidth: 1)
                            )
                    }
                }
            } label: {
                Label("Details", systemImage: "info.circle.fill").font(.headline)
            }

            GroupBox {
                TextEditor(text: $notes)
                    .frame(minHeight: 80)
                    .font(.body)
                    .scrollContentBackground(.hidden)
            } label: {
                Label("Notizen", systemImage: "note.text").font(.headline)
            }
        }
        .padding()
    }
}
