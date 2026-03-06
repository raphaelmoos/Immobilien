import SwiftUI
import UIKit
import SwiftData

struct ContactsTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var property: Property
    
    @State private var showAddContact = false
    @State private var selectedContact: PropertyContact?
    @State private var showDeleteAlert = false
    @State private var contactToDelete: PropertyContact?
    @State private var filterRole: ContactRole?
    @State private var searchText = ""
    
    var filteredContacts: [PropertyContact] {
        var contacts = property.contacts
        
        if let role = filterRole {
            contacts = contacts.filter { $0.role == role }
        }
        
        if !searchText.isEmpty {
            contacts = contacts.filter {
                $0.displayName.localizedCaseInsensitiveContains(searchText) ||
                $0.company.localizedCaseInsensitiveContains(searchText) ||
                $0.role.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return contacts.sorted { $0.lastName < $1.lastName }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Picker("Rolle", selection: $filterRole) {
                    Text("Alle Rollen")
                        .tag(nil as ContactRole?)
                    Divider()
                    ForEach(ContactRole.allCases) { role in
                        Label(role.rawValue, systemImage: role.icon)
                            .tag(role as ContactRole?)
                    }
                }
                .frame(width: 200)
                
                Spacer()
                
                TextField("Kontakte suchen…", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
                
                Button {
                    showAddContact = true
                } label: {
                    Label("Kontakt hinzufügen", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.bar)
            
            Divider()
            
            if filteredContacts.isEmpty {
                emptyState
            } else {
                contactList
            }
        }
        .sheet(isPresented: $showAddContact) {
            AddContactView { contact in
                property.contacts.append(contact)
            }
        }
        .sheet(item: $selectedContact) { contact in
            EditContactView(contact: contact)
        }
        .alert("Kontakt löschen?", isPresented: $showDeleteAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Löschen", role: .destructive) {
                if let contact = contactToDelete {
                    deleteContact(contact)
                }
            }
        } message: {
            if let contact = contactToDelete {
                Text("Möchten Sie \"\(contact.displayName)\" wirklich löschen?")
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            
            Text("Keine Kontakte")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            Text("Speichern Sie wichtige Kontakte wie Handwerker, Mieter oder Verwalter.")
                .font(.body)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 350)
            
            Button {
                showAddContact = true
            } label: {
                Label("Kontakt hinzufügen", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Contact List
    
    private var contactList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(filteredContacts) { contact in
                    ContactRowView(contact: contact) {
                        selectedContact = contact
                    } onCall: {
                        let sanitized = contact.phone
                            .components(separatedBy: CharacterSet(charactersIn: "0123456789+").inverted)
                            .joined()
                        if !sanitized.isEmpty, let url = URL(string: "tel:\(sanitized)") {
                            UIApplication.shared.open(url)
                        }
                    } onEmail: {
                        let email = contact.email
                        let isValidEmail = email.range(
                            of: #"^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#,
                            options: .regularExpression
                        ) != nil
                        if isValidEmail, let url = URL(string: "mailto:\(email)") {
                            UIApplication.shared.open(url)
                        }
                    } onDelete: {
                        contactToDelete = contact
                        showDeleteAlert = true
                    }
                }
            }
            .padding(20)
        }
    }
    
    private func deleteContact(_ contact: PropertyContact) {
        property.contacts.removeAll { $0.id == contact.id }
        modelContext.delete(contact)
    }
}

// MARK: - Contact Row

struct ContactRowView: View {
    let contact: PropertyContact
    var onEdit: () -> Void
    var onCall: () -> Void
    var onEmail: () -> Void
    var onDelete: () -> Void
    
    var body: some View {
        GroupBox {
            HStack(spacing: 14) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(roleColor.gradient)
                        .frame(width: 44, height: 44)
                    
                    if contact.initials.isEmpty {
                        Image(systemName: contact.role.icon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                    } else {
                        Text(contact.initials)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                
                // Info
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(contact.displayName)
                            .font(.body)
                            .fontWeight(.medium)
                        
                        if !contact.company.isEmpty {
                            Text("• \(contact.company)")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    HStack(spacing: 12) {
                        Label(contact.role.rawValue, systemImage: contact.role.icon)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        if !contact.phone.isEmpty {
                            Label(contact.phone, systemImage: "phone.fill")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        if !contact.email.isEmpty {
                            Label(contact.email, systemImage: "envelope.fill")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Action Buttons
                HStack(spacing: 8) {
                    if !contact.phone.isEmpty {
                        Button {
                            onCall()
                        } label: {
                            Image(systemName: "phone.fill")
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.green)
                        .help("Anrufen")
                    }
                    
                    if !contact.email.isEmpty {
                        Button {
                            onEmail()
                        } label: {
                            Image(systemName: "envelope.fill")
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.blue)
                        .help("E-Mail senden")
                    }
                    
                    Button {
                        onEdit()
                    } label: {
                        Image(systemName: "pencil")
                    }
                    .buttonStyle(.borderless)
                    .help("Bearbeiten")
                    
                    Button(role: .destructive) {
                        onDelete()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(.red)
                    .help("Löschen")
                }
            }
        }
    }
    
    private var roleColor: Color {
        switch contact.role {
        case .tenant: return .blue
        case .caretaker: return .orange
        case .plumber: return .cyan
        case .electrician: return .yellow
        case .painter: return .purple
        case .architect: return .indigo
        case .notary: return .brown
        case .insurance: return .teal
        case .oilSupplier: return .red
        case .chimneySweep: return .gray
        case .manager: return .green
        case .neighbor: return .mint
        case .other: return .secondary
        }
    }
}

// MARK: - Add Contact

struct AddContactView: View {
    @Environment(\.dismiss) private var dismiss
    var onSave: (PropertyContact) -> Void
    
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var company = ""
    @State private var role: ContactRole = .other
    @State private var phone = ""
    @State private var email = ""
    @State private var street = ""
    @State private var postalCode = ""
    @State private var city = ""
    @State private var notes = ""
    
    // MEDIUM-06: Trim whitespace before checking emptiness
    // LOW-01: German postal code must be exactly 5 digits
    private var isPostalCodeValid: Bool {
        postalCode.isEmpty || postalCode.range(of: #"^\d{5}$"#, options: .regularExpression) != nil
    }

    private var isValid: Bool {
        (!firstName.trimmingCharacters(in: .whitespaces).isEmpty ||
         !lastName.trimmingCharacters(in: .whitespaces).isEmpty ||
         !company.trimmingCharacters(in: .whitespaces).isEmpty) &&
        isPostalCodeValid
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Abbrechen") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Text("Neuer Kontakt")
                    .font(.headline)
                Spacer()
                Button("Hinzufügen") { save() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(!isValid)
            }
            .padding()
            .background(.bar)
            
            Divider()
            
            ScrollView {
                VStack(spacing: 16) {
                    GroupBox {
                        VStack(spacing: 10) {
                            HStack(spacing: 8) {
                                LabeledContent("Vorname") {
                                    TextField("Max", text: $firstName)
                                        .textFieldStyle(.roundedBorder)
                                }
                                LabeledContent("Nachname") {
                                    TextField("Mustermann", text: $lastName)
                                        .textFieldStyle(.roundedBorder)
                                }
                            }
                            LabeledContent("Firma") {
                                TextField("Optional", text: $company)
                                    .textFieldStyle(.roundedBorder)
                            }
                            LabeledContent("Rolle") {
                                Picker("", selection: $role) {
                                    ForEach(ContactRole.allCases) { r in
                                        Label(r.rawValue, systemImage: r.icon).tag(r)
                                    }
                                }
                                .labelsHidden()
                            }
                        }
                    } label: {
                        Label("Person", systemImage: "person.fill")
                            .font(.headline)
                    }
                    
                    GroupBox {
                        VStack(spacing: 10) {
                            LabeledContent("Telefon") {
                                TextField("+49 123 456789", text: $phone)
                                    .textFieldStyle(.roundedBorder)
                            }
                            LabeledContent("E-Mail") {
                                TextField("max@beispiel.de", text: $email)
                                    .textFieldStyle(.roundedBorder)
                            }
                        }
                    } label: {
                        Label("Kontaktdaten", systemImage: "phone.fill")
                            .font(.headline)
                    }
                    
                    GroupBox {
                        VStack(spacing: 10) {
                            LabeledContent("Straße") {
                                TextField("Musterstraße 1", text: $street)
                                    .textFieldStyle(.roundedBorder)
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
                    
                    GroupBox {
                        TextField("Optionale Notizen…", text: $notes, axis: .vertical)
                            .lineLimit(3...5)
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
        let contact = PropertyContact(
            firstName: firstName.trimmingCharacters(in: .whitespaces),
            lastName: lastName.trimmingCharacters(in: .whitespaces),
            company: company.trimmingCharacters(in: .whitespaces),
            role: role,
            phone: phone.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespaces),
            street: street.trimmingCharacters(in: .whitespaces),
            postalCode: postalCode.trimmingCharacters(in: .whitespaces),
            city: city.trimmingCharacters(in: .whitespaces),
            notes: notes
        )
        onSave(contact)
        dismiss()
    }
}

// MARK: - Edit Contact

struct EditContactView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var contact: PropertyContact

    // Local @State copies for encrypted fields — flushed to model on save
    @State private var phone = ""
    @State private var email = ""
    @State private var street = ""
    @State private var notes = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Text("Kontakt bearbeiten")
                    .font(.headline)
                Spacer()
                Button("Fertig") {
                    contact.phone = phone
                    contact.email = email
                    contact.street = street
                    contact.notes = notes
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding()
            .background(.bar)

            Divider()

            ScrollView {
                VStack(spacing: 16) {
                    GroupBox {
                        VStack(spacing: 10) {
                            HStack(spacing: 8) {
                                LabeledContent("Vorname") {
                                    TextField("Vorname", text: $contact.firstName)
                                        .textFieldStyle(.roundedBorder)
                                }
                                LabeledContent("Nachname") {
                                    TextField("Nachname", text: $contact.lastName)
                                        .textFieldStyle(.roundedBorder)
                                }
                            }
                            LabeledContent("Firma") {
                                TextField("Firma", text: $contact.company)
                                    .textFieldStyle(.roundedBorder)
                            }
                            LabeledContent("Rolle") {
                                Picker("", selection: $contact.role) {
                                    ForEach(ContactRole.allCases) { r in
                                        Label(r.rawValue, systemImage: r.icon).tag(r)
                                    }
                                }
                                .labelsHidden()
                            }
                        }
                    } label: {
                        Label("Person", systemImage: "person.fill").font(.headline)
                    }
                    
                    GroupBox {
                        VStack(spacing: 10) {
                            LabeledContent("Telefon") {
                                TextField("Telefon", text: $phone)
                                    .textFieldStyle(.roundedBorder)
                            }
                            LabeledContent("E-Mail") {
                                TextField("E-Mail", text: $email)
                                    .textFieldStyle(.roundedBorder)
                            }
                        }
                    } label: {
                        Label("Kontaktdaten", systemImage: "phone.fill").font(.headline)
                    }

                    GroupBox {
                        VStack(spacing: 10) {
                            LabeledContent("Straße") {
                                TextField("Straße", text: $street)
                                    .textFieldStyle(.roundedBorder)
                            }
                            HStack(spacing: 8) {
                                LabeledContent("PLZ") {
                                    TextField("PLZ", text: $contact.postalCode)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 80)
                                }
                                LabeledContent("Ort") {
                                    TextField("Ort", text: $contact.city)
                                        .textFieldStyle(.roundedBorder)
                                }
                            }
                        }
                    } label: {
                        Label("Adresse", systemImage: "map.fill").font(.headline)
                    }

                    GroupBox {
                        TextField("Notizen…", text: $notes, axis: .vertical)
                            .lineLimit(3...5)
                    } label: {
                        Label("Notizen", systemImage: "note.text").font(.headline)
                    }
                }
                .padding()
            }
        }

        .onAppear {
            phone = contact.phone
            email = contact.email
            street = contact.street
            notes = contact.notes
        }
    }
}
