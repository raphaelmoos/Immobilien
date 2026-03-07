import SwiftUI
import SwiftData

struct RemindersTabView: View {
    @Bindable var property: Property
    @Environment(\.modelContext) private var modelContext

    @State private var showAddReminder = false
    @State private var selectedReminder: PropertyReminder?
    @State private var filterCategory: ReminderCategory?
    @State private var filterPriority: ReminderPriority?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Filter row
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "Alle", isSelected: filterCategory == nil && filterPriority == nil) {
                            filterCategory = nil
                            filterPriority = nil
                        }
                        ForEach(ReminderPriority.allCases) { priority in
                            FilterChip(
                                label: priority.rawValue,
                                icon: priority.icon,
                                color: priority.swiftUIColor,
                                isSelected: filterPriority == priority
                            ) {
                                filterPriority = filterPriority == priority ? nil : priority
                                filterCategory = nil
                            }
                        }
                        Divider().frame(height: 20)
                        ForEach(ReminderCategory.allCases) { cat in
                            FilterChip(
                                label: cat.rawValue,
                                icon: cat.icon,
                                color: cat.swiftUIColor,
                                isSelected: filterCategory == cat
                            ) {
                                filterCategory = filterCategory == cat ? nil : cat
                                filterPriority = nil
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }

                if filteredReminders.isEmpty {
                    ContentUnavailableView(
                        "Keine Erinnerungen",
                        systemImage: "bell.slash",
                        description: Text("Tippen Sie auf +, um eine Erinnerung hinzuzufügen")
                    )
                    .frame(height: 300)
                } else {
                    ForEach(statusGroups, id: \.0) { group, reminders in
                        ReminderGroupSection(
                            title: group,
                            reminders: reminders,
                            onTap: { selectedReminder = $0 },
                            onToggle: { toggleCompletion($0) }
                        )
                    }
                }
            }
            .padding(.vertical, 20)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    HapticFeedback.light()
                    showAddReminder = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddReminder) {
            AddReminderView(property: property)
        }
        .sheet(item: $selectedReminder) { reminder in
            EditReminderView(reminder: reminder)
        }
    }

    // MARK: - Grouping

    private var filteredReminders: [PropertyReminder] {
        property.reminders.filter { reminder in
            if let cat = filterCategory, reminder.category != cat { return false }
            if let pri = filterPriority, reminder.priority != pri { return false }
            return true
        }
    }

    private var statusGroups: [(String, [PropertyReminder])] {
        let overdue = filteredReminders.filter { $0.isOverdue }.sorted { $0.dueDate < $1.dueDate }
        let dueSoon = filteredReminders.filter { $0.isDueSoon && !$0.isOverdue }.sorted { $0.dueDate < $1.dueDate }
        let planned = filteredReminders.filter { !$0.isCompleted && !$0.isOverdue && !$0.isDueSoon }.sorted { $0.dueDate < $1.dueDate }
        let completed = filteredReminders.filter { $0.isCompleted }.sorted { ($0.completedDate ?? $0.dueDate) > ($1.completedDate ?? $1.dueDate) }

        return [
            ("Überfällig", overdue),
            ("Bald fällig", dueSoon),
            ("Geplant", planned),
            ("Erledigt", completed)
        ].filter { !$0.1.isEmpty }
    }

    private func toggleCompletion(_ reminder: PropertyReminder) {
        HapticFeedback.medium()
        reminder.isCompleted.toggle()
        reminder.completedDate = reminder.isCompleted ? Date() : nil
    }
}

// MARK: - Group Section

private struct ReminderGroupSection: View {
    let title: String
    let reminders: [PropertyReminder]
    let onTap: (PropertyReminder) -> Void
    let onToggle: (PropertyReminder) -> Void

    var headerColor: Color {
        switch title {
        case "Überfällig": return .red
        case "Bald fällig": return .orange
        case "Erledigt": return .secondary
        default: return .primary
        }
    }

    var body: some View {
        GroupBox {
            VStack(spacing: 0) {
                ForEach(Array(reminders.enumerated()), id: \.element.id) { index, reminder in
                    if index > 0 { Divider() }
                    ReminderRow(reminder: reminder, onToggle: { onToggle(reminder) })
                        .contentShape(Rectangle())
                        .onTapGesture { onTap(reminder) }
                }
            }
        } label: {
            Label(title, systemImage: sectionIcon)
                .foregroundStyle(headerColor)
                .font(.headline)
        }
        .padding(.horizontal, 20)
    }

    private var sectionIcon: String {
        switch title {
        case "Überfällig": return "exclamationmark.triangle.fill"
        case "Bald fällig": return "clock.fill"
        case "Erledigt": return "checkmark.circle.fill"
        default: return "calendar"
        }
    }
}

// MARK: - Reminder Row

private struct ReminderRow: View {
    let reminder: PropertyReminder
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(reminder.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)

            ZStack {
                Circle()
                    .fill(reminder.category.swiftUIColor.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: reminder.category.icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(reminder.category.swiftUIColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(reminder.title)
                    .font(.callout)
                    .fontWeight(.medium)
                    .strikethrough(reminder.isCompleted)
                    .foregroundStyle(reminder.isCompleted ? .secondary : .primary)

                HStack(spacing: 6) {
                    Text(reminder.dueDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(reminder.isOverdue ? .red : .secondary)

                    Label(reminder.priority.rawValue, systemImage: reminder.priority.icon)
                        .font(.caption)
                        .foregroundStyle(reminder.priority.swiftUIColor)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Filter Chip

private struct FilterChip: View {
    let label: String
    var icon: String? = nil
    var color: Color = .accentColor
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption2)
                }
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? color.opacity(0.15) : Color(.systemFill))
            .foregroundStyle(isSelected ? color : .secondary)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isSelected ? color : Color.clear, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Add Reminder View

struct AddReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let property: Property

    @State private var title = ""
    @State private var dueDate = Date()
    @State private var category: ReminderCategory = .other
    @State private var priority: ReminderPriority = .medium
    @State private var notes = ""
    @State private var isRecurring = false
    @State private var recurringInterval: RecurringInterval = .monthly
    @State private var notificationEnabled = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    GroupBox {
                        VStack(spacing: 12) {
                            TextField("Titel", text: $title)
                                .textFieldStyle(.roundedBorder)

                            DatePicker("Fällig am", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])

                            Picker("Kategorie", selection: $category) {
                                ForEach(ReminderCategory.allCases) { cat in
                                    Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                                }
                            }

                            Picker("Priorität", selection: $priority) {
                                ForEach(ReminderPriority.allCases) { p in
                                    Label(p.rawValue, systemImage: p.icon).tag(p)
                                }
                            }
                        }
                    } label: {
                        Label("Details", systemImage: "info.circle.fill")
                    }

                    GroupBox {
                        VStack(spacing: 8) {
                            Toggle("Benachrichtigung", isOn: $notificationEnabled)
                            Toggle("Wiederkehrend", isOn: $isRecurring)
                            if isRecurring {
                                Picker("Intervall", selection: $recurringInterval) {
                                    ForEach(RecurringInterval.allCases) { interval in
                                        Text(interval.rawValue).tag(interval)
                                    }
                                }
                            }
                        }
                    } label: {
                        Label("Optionen", systemImage: "gearshape.fill")
                    }

                    GroupBox {
                        TextEditor(text: $notes)
                            .frame(minHeight: 80)
                    } label: {
                        Label("Notizen", systemImage: "note.text")
                    }
                }
                .padding(20)
            }
            .navigationTitle("Erinnerung hinzufügen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Hinzufügen") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let reminder = PropertyReminder(
            title: title.trimmingCharacters(in: .whitespaces),
            dueDate: dueDate,
            category: category,
            priority: priority,
            notes: notes,
            isRecurring: isRecurring,
            recurringInterval: isRecurring ? recurringInterval : nil,
            notificationEnabled: notificationEnabled
        )
        reminder.property = property
        property.reminders.append(reminder)
        modelContext.insert(reminder)
        HapticFeedback.success()
        dismiss()
    }
}

// MARK: - Edit Reminder View

struct EditReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var reminder: PropertyReminder

    @State private var title = ""
    @State private var dueDate = Date()
    @State private var category: ReminderCategory = .other
    @State private var priority: ReminderPriority = .medium
    @State private var notes = ""
    @State private var isRecurring = false
    @State private var recurringInterval: RecurringInterval = .monthly
    @State private var notificationEnabled = true
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    GroupBox {
                        VStack(spacing: 12) {
                            TextField("Titel", text: $title)
                                .textFieldStyle(.roundedBorder)

                            DatePicker("Fällig am", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])

                            Picker("Kategorie", selection: $category) {
                                ForEach(ReminderCategory.allCases) { cat in
                                    Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                                }
                            }

                            Picker("Priorität", selection: $priority) {
                                ForEach(ReminderPriority.allCases) { p in
                                    Label(p.rawValue, systemImage: p.icon).tag(p)
                                }
                            }
                        }
                    } label: {
                        Label("Details", systemImage: "info.circle.fill")
                    }

                    GroupBox {
                        VStack(spacing: 8) {
                            Toggle("Benachrichtigung", isOn: $notificationEnabled)
                            Toggle("Wiederkehrend", isOn: $isRecurring)
                            if isRecurring {
                                Picker("Intervall", selection: $recurringInterval) {
                                    ForEach(RecurringInterval.allCases) { interval in
                                        Text(interval.rawValue).tag(interval)
                                    }
                                }
                            }
                        }
                    } label: {
                        Label("Optionen", systemImage: "gearshape.fill")
                    }

                    GroupBox {
                        TextEditor(text: $notes)
                            .frame(minHeight: 80)
                    } label: {
                        Label("Notizen", systemImage: "note.text")
                    }

                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Erinnerung löschen", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .padding(20)
            }
            .navigationTitle("Erinnerung bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") { saveChanges() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog(
                "Erinnerung löschen?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Löschen", role: .destructive) { deleteReminder() }
            } message: {
                Text("Diese Aktion kann nicht rückgängig gemacht werden.")
            }
        }
        .onAppear { loadData() }
    }

    private func loadData() {
        title = reminder.title
        dueDate = reminder.dueDate
        category = reminder.category
        priority = reminder.priority
        notes = reminder.notes
        isRecurring = reminder.isRecurring
        recurringInterval = reminder.recurringInterval ?? .monthly
        notificationEnabled = reminder.notificationEnabled
    }

    private func saveChanges() {
        reminder.title = title.trimmingCharacters(in: .whitespaces)
        reminder.dueDate = dueDate
        reminder.category = category
        reminder.priority = priority
        reminder.notes = notes
        reminder.isRecurring = isRecurring
        reminder.recurringInterval = isRecurring ? recurringInterval : nil
        reminder.notificationEnabled = notificationEnabled
        HapticFeedback.success()
        dismiss()
    }

    private func deleteReminder() {
        if let property = reminder.property,
           let index = property.reminders.firstIndex(where: { $0.id == reminder.id }) {
            property.reminders.remove(at: index)
        }
        modelContext.delete(reminder)
        dismiss()
    }
}
