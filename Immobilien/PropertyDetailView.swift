import SwiftUI

struct PropertyDetailView: View {
    @Bindable var property: Property
    @Binding var selectedTab: DetailTab
    
    var body: some View {
        VStack(spacing: 0) {
            // Tab Bar
            tabBar
            
            Divider()
            
            // Content
            Group {
                switch selectedTab {
                case .overview:
                    OverviewTabView(property: property)
                case .finances:
                    FinancesTabView(property: property)
                case .documents:
                    DocumentsTabView(property: property)
                case .photos:
                    PhotosTabView(property: property)
                case .oilLevel:
                    OilLevelTabView(property: property)
                case .contacts:
                    ContactsTabView(property: property)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle(property.name)
    }
    
    private var tabBar: some View {
        HStack(spacing: 4) {
            ForEach(DetailTab.allCases) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 12, weight: .semibold))
                        Text(tab.rawValue)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(
                        selectedTab == tab
                        ? AnyShapeStyle(Color.accentColor.opacity(0.12))
                        : AnyShapeStyle(Color.clear)
                    )
                    .foregroundStyle(selectedTab == tab ? .primary : .secondary)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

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
        case .house: return .blue
        case .apartment: return .purple
        case .commercial: return .orange
        case .land: return .green
        case .garage: return .gray
        case .other: return .teal
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Card
                GroupBox {
                    VStack(alignment: .leading, spacing: 16) {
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
                                        Text("Letzter Eintrag: \(latest.date.formatted(date: .abbreviated, time: .omitted))")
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
                                            Text("(\(contact.role.rawValue))")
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
                                Button("Fertig") {
                                    isEditing = false
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                            }
                        } else {
                            if property.notes.isEmpty {
                                Text("Keine Notizen vorhanden. Klicken Sie auf \"Bearbeiten\" um Notizen hinzuzufügen.")
                                    .foregroundStyle(.tertiary)
                                    .font(.body)
                            } else {
                                Text(property.notes)
                                    .font(.body)
                                    .textSelection(.enabled)
                            }
                            
                            HStack {
                                Spacer()
                                Button("Bearbeiten") {
                                    isEditing = true
                                }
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

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        GroupBox {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
    }
}

// MARK: - Gauge View

struct GaugeView: View {
    let percentage: Double
    
    var color: Color {
        switch percentage {
        case 0..<20: return .red
        case 20..<40: return .orange
        case 40..<70: return .yellow
        default: return .green
        }
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 5)
            
            Circle()
                .trim(from: 0, to: percentage / 100)
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            Text("\(Int(percentage))%")
                .font(.system(size: 11, weight: .bold, design: .rounded))
        }
    }
}
