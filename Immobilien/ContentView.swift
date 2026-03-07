import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Property.name) private var properties: [Property]
    
    @State private var selectedProperty: Property?
    @State private var showAddProperty = false
    @State private var searchText = ""
    @State private var showDeleteConfirmation = false
    @State private var propertyToDelete: Property?
    @State private var showEditProperty = false
    @State private var propertyToEdit: Property?
    
    var filteredProperties: [Property] {
        if searchText.isEmpty { return properties }
        return properties.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.city.localizedCaseInsensitiveContains(searchText) ||
            $0.street.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detailView
        }
        .navigationSplitViewStyle(.balanced)
        .sheet(isPresented: $showAddProperty) {
            AddPropertyView { newProperty in
                modelContext.insert(newProperty)
                selectedProperty = newProperty
            }
        }
        .sheet(item: $propertyToEdit) { property in
            EditPropertyView(property: property)
        }
        .alert("Immobilie löschen?", isPresented: $showDeleteConfirmation) {
            Button("Abbrechen", role: .cancel) {}
            Button("Löschen", role: .destructive) {
                if let property = propertyToDelete {
                    deleteProperty(property)
                }
            }
        } message: {
            if let property = propertyToDelete {
                Text("Möchten Sie \"\(property.name)\" wirklich unwiderruflich löschen? Alle zugehörigen Dokumente, Fotos und Einträge werden ebenfalls gelöscht.")
            }
        }
    }
    
    // MARK: - Sidebar
    
    private var sidebar: some View {
        VStack(spacing: 0) {
            List(selection: $selectedProperty) {
                if filteredProperties.isEmpty && !searchText.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    ForEach(filteredProperties) { property in
                        PropertyRowView(property: property)
                            .tag(property)
                            .contextMenu {
                                Button {
                                    propertyToEdit = property
                                } label: {
                                    Label("Bearbeiten", systemImage: "pencil")
                                }
                                
                                Divider()
                                
                                Button(role: .destructive) {
                                    propertyToDelete = property
                                    showDeleteConfirmation = true
                                } label: {
                                    Label("Löschen", systemImage: "trash")
                                }
                            }
                    }
                }
            }
            .listStyle(.sidebar)
            .searchable(text: $searchText, prompt: "Immobilie suchen…")
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Button {
                    showAddProperty = true
                } label: {
                    Label("Neue Immobilie", systemImage: "plus")
                }
                .buttonStyle(.borderless)
                .padding(.horizontal)
                .padding(.vertical, 10)
                
                Spacer()
                
                Text("\(properties.count) Immobilie\(properties.count == 1 ? "" : "n")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }
            .background(.bar)
        }
        .navigationSplitViewColumnWidth(min: 250, ideal: 280, max: 350)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddProperty = true
                } label: {
                    Image(systemName: "plus")
                }
                .help("Neue Immobilie hinzufügen")
            }
        }
    }
    
    // MARK: - Detail
    
    @ViewBuilder
    private var detailView: some View {
        if let property = selectedProperty {
            PropertyDetailView_iOS(property: property)
        } else {
            emptyState
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "house.lodge.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)
            
            Text("Keine Immobilie ausgewählt")
                .font(.title2)
                .foregroundStyle(.secondary)
            
            Text("Wählen Sie eine Immobilie aus der Seitenleiste oder erstellen Sie eine neue.")
                .font(.body)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
            
            if properties.isEmpty {
                Button {
                    showAddProperty = true
                } label: {
                    Label("Erste Immobilie anlegen", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Actions
    
    private func deleteProperty(_ property: Property) {
        if selectedProperty == property {
            selectedProperty = nil
        }
        modelContext.delete(property)
    }
}

enum DetailTab: String, CaseIterable, Identifiable {
    case overview = "Übersicht"
    case finances = "Finanzen"
    case documents = "Dokumente"
    case photos = "Fotos"
    case oilLevel = "Ölstand"
    case contacts = "Kontakte"
    case reminders = "Erinnerungen"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .overview: return "info.circle.fill"
        case .finances: return "eurosign.circle.fill"
        case .documents: return "doc.fill"
        case .photos: return "photo.fill"
        case .oilLevel: return "fuelpump.fill"
        case .contacts: return "person.2.fill"
        case .reminders: return "bell.fill"
        }
    }
}

// MARK: - Property Row

struct PropertyRowView: View {
    let property: Property
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(colorForType.gradient)
                    .frame(width: 36, height: 36)
                
                Image(systemName: property.propertyType.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(property.name)
                    .font(.body)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(property.fullAddress)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }
    
    private var colorForType: Color {
        switch property.propertyType {
        case .house: return .blue
        case .apartment: return .purple
        case .commercial: return .orange
        case .land: return .green
        case .garage: return .gray
        case .other: return .teal
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Property.self, inMemory: true)
}
