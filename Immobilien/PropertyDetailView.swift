import SwiftUI

// MARK: - Overview Tab

struct OverviewTabView: View {
    @Bindable var property: Property
    @State private var isEditing = false

    private let currencyFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "EUR"
        f.locale = Locale(identifier: "de_DE")
        return f
    }()

    private var typeColor: Color {
        switch property.propertyType {
        case .house:      return .blue
        case .apartment:  return .purple
        case .commercial: return .orange
        case .land:       return .green
        case .garage:     return .gray
        case .other:      return .teal
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Card
                GroupBox {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Image(systemName: property.propertyType.icon)
                                    .font(.title2)
                                    .foregroundStyle(typeColor)
                                Text(property.name)
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            Text(property.fullAddress)
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(property.propertyType.rawValue)
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(typeColor.opacity(0.1))
                            .foregroundStyle(typeColor)
                            .clipShape(Capsule())
                    }
                }

                // Stats Grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    StatCard(
                        title: "Fläche",
                        value: property.area > 0 ? "\(Int(property.area)) m²" : "—",
                        icon: "ruler.fill",
                        color: .blue
                    )
                    StatCard(
                        title: "Kaufpreis",
                        value: property.purchasePrice > 0
                            ? currencyFormatter.string(from: NSNumber(value: property.purchasePrice)) ?? "—"
                            : "—",
                        icon: "eurosign.circle.fill",
                        color: .green
                    )
                    StatCard(
                        title: "Dokumente",
                        value: "\(property.documents.count)",
                        icon: "doc.fill",
                        color: .orange
                    )
                    StatCard(
                        title: "Fotos",
                        value: "\(property.photos.count)",
                        icon: "photo.fill",
                        color: .purple
                    )
                }

                HStack(spacing: 12) {
                    // Oil Level Summary
                    GroupBox {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Ölstand", systemImage: "fuelpump.fill")
                                .font(.headline)

                            if let latest = property.oilLevelEntries.sorted(by: { $0.date > $1.date }).first {
                                HStack {
                                    GaugeView(percentage: latest.fillPercentage)
                                        .frame(width: 48, height: 48)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("\(Int(latest.levelInLiters)) Liter")
                                            .font(.title3)
                                            .fontWeight(.semibold)
                                        Text("Stand: \(latest.date.formatted(date: .abbreviated, time: .omitted))")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            } else {
                                Text("Noch keine Einträge")
                                    .foregroundStyle(.secondary)
                                    .font(.body)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Contacts Summary
                    GroupBox {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Kontakte", systemImage: "person.2.fill")
                                .font(.headline)

                            if property.contacts.isEmpty {
                                Text("Noch keine Kontakte")
                                    .foregroundStyle(.secondary)
                                    .font(.body)
                            } else {
                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(property.contacts.prefix(3)) { contact in
                                        HStack(spacing: 6) {
                                            Image(systemName: contact.role.icon)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            Text(contact.displayName)
                                                .font(.callout)
                                            Text(contact.role.rawValue)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    if property.contacts.count > 3 {
                                        Text("+ \(property.contacts.count - 3) weitere")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                // Notes
                GroupBox {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Notizen", systemImage: "note.text")
                            .font(.headline)

                        if isEditing {
                            TextEditor(text: $property.notes)
                                .frame(minHeight: 100)
                                .scrollContentBackground(.hidden)
                            HStack {
                                Spacer()
                                Button("Fertig") { isEditing = false }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.small)
                            }
                        } else {
                            if property.notes.isEmpty {
                                Text("Keine Notizen vorhanden.")
                                    .foregroundStyle(.tertiary)
                                    .font(.body)
                            } else {
                                Text(property.notes)
                                    .font(.body)
                                    .textSelection(.enabled)
                            }
                            HStack {
                                Spacer()
                                Button("Bearbeiten") { isEditing = true }
                                    .controlSize(.small)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(20)
        }
    }
}
