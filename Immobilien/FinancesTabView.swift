import SwiftUI
import SwiftData
import Charts

struct FinancesTabView: View {
    @Bindable var property: Property
    @State private var showAddExpense = false
    @State private var selectedPeriod: TimePeriod = .year
    @State private var selectedExpense: PropertyExpense?
    @State private var showingExpenseDetail = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Summary Cards
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    FinancialSummaryCard(
                        title: "Einnahmen",
                        amount: filteredIncome,
                        icon: "arrow.down.circle.fill",
                        color: .green
                    )
                    
                    FinancialSummaryCard(
                        title: "Ausgaben",
                        amount: filteredExpenses,
                        icon: "arrow.up.circle.fill",
                        color: .red
                    )
                    
                    FinancialSummaryCard(
                        title: "Cashflow",
                        amount: filteredIncome - filteredExpenses,
                        icon: "chart.line.uptrend.xyaxis",
                        color: filteredIncome >= filteredExpenses ? .green : .red,
                        showSign: true
                    )
                    
                    FinancialSummaryCard(
                        title: "ROI",
                        amount: property.roi,
                        icon: "percent",
                        color: property.roi >= 0 ? .green : .red,
                        isPercentage: true
                    )
                }
                
                // Period Filter
                Picker("Zeitraum", selection: $selectedPeriod) {
                    ForEach(TimePeriod.allCases) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                
                // Chart
                if !property.expenses.isEmpty {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Ausgaben nach Kategorie", systemImage: "chart.pie.fill")
                                .font(.headline)
                            
                            Chart(categoryData) { item in
                                SectorMark(
                                    angle: .value("Betrag", item.amount),
                                    innerRadius: .ratio(0.5),
                                    angularInset: 2
                                )
                                .foregroundStyle(by: .value("Kategorie", item.category.rawValue))
                                .cornerRadius(4)
                            }
                            .frame(height: 250)
                        }
                    }
                }
                
                // Recent Transactions
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Transaktionen", systemImage: "list.bullet.rectangle.fill")
                                .font(.headline)
                            
                            Spacer()
                            
                            Button {
                                HapticFeedback.light()
                                showAddExpense = true
                            } label: {
                                Label("Hinzufügen", systemImage: "plus.circle.fill")
                                    .font(.callout)
                                    .fontWeight(.medium)
                            }
                        }
                        
                        if filteredTransactions.isEmpty {
                            ContentUnavailableView(
                                "Keine Transaktionen",
                                systemImage: "eurosign.circle",
                                description: Text("Fügen Sie Einnahmen oder Ausgaben hinzu")
                            )
                            .frame(height: 200)
                        } else {
                            ForEach(filteredTransactions) { expense in
                                Button {
                                    HapticFeedback.light()
                                    selectedExpense = expense
                                    showingExpenseDetail = true
                                } label: {
                                    ExpenseRow(expense: expense)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .sheet(isPresented: $showAddExpense) {
            AddExpenseView(property: property)
        }
        .sheet(item: $selectedExpense) { expense in
            ExpenseDetailView(expense: expense, property: property)
        }
    }
    
    // MARK: - Computed Properties
    
    private var filteredTransactions: [PropertyExpense] {
        property.expenses
            .filter { $0.date >= selectedPeriod.startDate }
            .sorted { $0.date > $1.date }
    }
    
    private var filteredIncome: Double {
        filteredTransactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var filteredExpenses: Double {
        filteredTransactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var categoryData: [CategoryData] {
        let expensesByCategory = Dictionary(grouping: filteredTransactions.filter { $0.type == .expense }) { $0.category }
        return expensesByCategory.map { CategoryData(category: $0.key, amount: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.amount > $1.amount }
    }
}

// MARK: - Category Data

struct CategoryData: Identifiable {
    let id = UUID()
    let category: ExpenseCategory
    let amount: Double
}

// MARK: - Supporting Views

struct ExpenseRow: View {
    let expense: PropertyExpense
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: expense.category.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(categoryColor)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.name)
                    .font(.callout)
                    .fontWeight(.medium)
                
                HStack(spacing: 6) {
                    Text(expense.category.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    if expense.isRecurring, let interval = expense.recurringInterval {
                        Text("•")
                            .foregroundStyle(.tertiary)
                        Text(interval.rawValue)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Spacer()
            
            // Amount
            VStack(alignment: .trailing, spacing: 2) {
                Text(expense.formattedAmount)
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundStyle(expense.type == .income ? .green : .red)
                
                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var categoryColor: Color { expense.category.swiftUIColor }
}

// MARK: - Time Period

enum TimePeriod: String, CaseIterable, Identifiable {
    case month = "Monat"
    case quarter = "Quartal"
    case year = "Jahr"
    case all = "Gesamt"
    
    var id: String { rawValue }
    
    var startDate: Date {
        let calendar = Calendar.current
        switch self {
        case .month:
            return calendar.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        case .quarter:
            return calendar.date(byAdding: .month, value: -3, to: Date()) ?? Date()
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: Date()) ?? Date()
        case .all:
            return Date.distantPast
        }
    }
}

// MARK: - Add Expense View

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let property: Property
    
    @State private var name = ""
    @State private var amount = ""
    @State private var date = Date()
    @State private var category = ExpenseCategory.other
    @State private var type = ExpenseType.expense
    @State private var isRecurring = false
    @State private var recurringInterval = RecurringInterval.monthly
    @State private var notes = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    GroupBox {
                        VStack(spacing: 12) {
                            TextField("Name", text: $name)
                                .textFieldStyle(.roundedBorder)

                            Picker("Typ", selection: $type) {
                                ForEach(ExpenseType.allCases, id: \.self) { t in
                                    Text(t.rawValue).tag(t)
                                }
                            }
                            .pickerStyle(.segmented)

                            TextField("Betrag (€)", text: $amount)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)

                            DatePicker("Datum", selection: $date, displayedComponents: .date)

                            Picker("Kategorie", selection: $category) {
                                ForEach(ExpenseCategory.allCases) { cat in
                                    Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                                }
                            }
                        }
                    } label: {
                        Label("Details", systemImage: "info.circle.fill")
                    }

                    GroupBox {
                        VStack(spacing: 8) {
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
                        Label("Wiederholung", systemImage: "repeat")
                    }

                    GroupBox {
                        TextEditor(text: $notes)
                            .frame(minHeight: 100)
                    } label: {
                        Label("Notizen", systemImage: "note.text")
                    }
                }
                .padding(20)
            }
            .navigationTitle("Transaktion hinzufügen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Hinzufügen") { addExpense() }
                        .disabled(name.isEmpty || amount.isEmpty)
                }
            }
        }
    }
    
    private func addExpense() {
        guard let amountValue = Double(amount.replacingOccurrences(of: ",", with: ".")) else { return }
        
        let expense = PropertyExpense(
            name: name,
            amount: amountValue,
            date: date,
            category: category,
            type: type,
            isRecurring: isRecurring,
            recurringInterval: isRecurring ? recurringInterval : nil,
            notes: notes
        )
        
        expense.property = property
        property.expenses.append(expense)
        modelContext.insert(expense)
        
        HapticFeedback.success()
        dismiss()
    }
}

// MARK: - Expense Detail View

struct ExpenseDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let expense: PropertyExpense
    let property: Property
    
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        NavigationStack {
        ScrollView {
            VStack(spacing: 20) {
                // Amount Header
                GroupBox {
                    VStack(spacing: 8) {
                        Image(systemName: expense.category.icon)
                            .font(.system(size: 40))
                            .foregroundStyle(categoryColor)
                        
                        Text(expense.formattedAmount)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(expense.type == .income ? .green : .red)
                        
                        Text(expense.category.rawValue)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                
                // Details
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRow(label: "Name", value: expense.name)
                        Divider()
                        DetailRow(label: "Datum", value: expense.date.formatted(date: .long, time: .omitted))
                        Divider()
                        DetailRow(label: "Typ", value: expense.type.rawValue)
                        
                        if expense.isRecurring, let interval = expense.recurringInterval {
                            Divider()
                            DetailRow(label: "Wiederholung", value: interval.rawValue)
                        }
                    }
                }
                
                if !expense.notes.isEmpty {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Notizen", systemImage: "note.text")
                                .font(.headline)
                            Text(expense.notes)
                                .font(.body)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label("Transaktion löschen", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .padding(20)
        }
        .navigationTitle("Transaktion")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fertig") {
                    dismiss()
                }
            }
        }
        .confirmationDialog(
            "Transaktion löschen?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Löschen", role: .destructive) {
                deleteExpense()
            }
        } message: {
            Text("Diese Aktion kann nicht rückgängig gemacht werden.")
        }
        } // NavigationStack
    }
    
    private var categoryColor: Color { expense.category.swiftUIColor }

    private func deleteExpense() {
        if let index = property.expenses.firstIndex(where: { $0.id == expense.id }) {
            property.expenses.remove(at: index)
        }
        modelContext.delete(expense)
        dismiss()
    }
}

