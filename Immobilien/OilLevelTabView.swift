import SwiftUI
import Charts
import SwiftData

struct OilLevelTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var property: Property
    
    @State private var showAddEntry = false
    @State private var showDeleteAlert = false
    @State private var entryToDelete: OilLevelEntry?
    
    var sortedEntries: [OilLevelEntry] {
        property.oilLevelEntries.sorted { $0.date > $1.date }
    }
    
    var chartEntries: [OilLevelEntry] {
        property.oilLevelEntries.sorted { $0.date < $1.date }
    }
    
    var averageConsumption: Double? {
        let entries = chartEntries.filter { !$0.wasRefilled }
        guard entries.count >= 2 else { return nil }
        
        var totalDays = 0.0
        var totalConsumed = 0.0
        
        for i in 1..<entries.count {
            let days = entries[i].date.timeIntervalSince(entries[i-1].date) / 86400
            let consumed = entries[i-1].levelInLiters - entries[i].levelInLiters
            if consumed > 0 && days > 0 {
                totalDays += days
                totalConsumed += consumed
            }
        }
        
        guard totalDays > 0 else { return nil }
        return (totalConsumed / totalDays) * 30 // per month
    }
    
    var estimatedEmptyDate: Date? {
        guard let latest = sortedEntries.first,
              let avgMonthly = averageConsumption,
              avgMonthly > 0 else { return nil }
        
        let monthsLeft = latest.levelInLiters / avgMonthly
        return Calendar.current.date(byAdding: .day, value: Int(monthsLeft * 30), to: latest.date)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                if let latest = sortedEntries.first {
                    HStack(spacing: 16) {
                        GaugeView(percentage: latest.fillPercentage)
                            .frame(width: 32, height: 32)
                        
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Aktuell: \(Int(latest.levelInLiters)) / \(Int(latest.tankCapacity)) Liter")
                                .font(.callout)
                                .fontWeight(.medium)
                            Text("Stand: \(latest.date.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                Button {
                    showAddEntry = true
                } label: {
                    Label("Eintrag hinzufügen", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.bar)
            
            Divider()
            
            if property.oilLevelEntries.isEmpty {
                emptyState
            } else {
                content
            }
        }
        .sheet(isPresented: $showAddEntry) {
            AddOilLevelEntryView(property: property) { entry in
                property.oilLevelEntries.append(entry)
            }
        }
        .alert("Eintrag löschen?", isPresented: $showDeleteAlert) {
            Button("Abbrechen", role: .cancel) {}
            Button("Löschen", role: .destructive) {
                if let entry = entryToDelete {
                    deleteEntry(entry)
                }
            }
        // LOW-03: Include entry date and level so the user knows which entry will be deleted
        } message: {
            if let entry = entryToDelete {
                Text("Möchten Sie den Eintrag vom \(entry.date.formatted(date: .abbreviated, time: .omitted)) (\(Int(entry.levelInLiters)) Liter) wirklich löschen?")
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "fuelpump.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            
            Text("Keine Ölstand-Einträge")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            Text("Tragen Sie regelmäßig den Ölstand ein, um den Verbrauch zu überwachen.")
                .font(.body)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 350)
            
            Button {
                showAddEntry = true
            } label: {
                Label("Ersten Eintrag anlegen", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Content
    
    private var content: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Chart
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ölstand-Verlauf")
                            .font(.headline)
                        
                        Chart {
                            ForEach(chartEntries) { entry in
                                LineMark(
                                    x: .value("Datum", entry.date),
                                    y: .value("Liter", entry.levelInLiters)
                                )
                                .foregroundStyle(Color.blue.gradient)
                                .lineStyle(StrokeStyle(lineWidth: 2.5))
                                .interpolationMethod(.catmullRom)
                                
                                AreaMark(
                                    x: .value("Datum", entry.date),
                                    y: .value("Liter", entry.levelInLiters)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.3), .blue.opacity(0.05)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .interpolationMethod(.catmullRom)
                                
                                PointMark(
                                    x: .value("Datum", entry.date),
                                    y: .value("Liter", entry.levelInLiters)
                                )
                                .foregroundStyle(entry.wasRefilled ? .green : .blue)
                                .symbolSize(entry.wasRefilled ? 80 : 40)
                                .annotation(position: .top, spacing: 4) {
                                    if entry.wasRefilled {
                                        Image(systemName: "arrow.up.circle.fill")
                                            .font(.caption2)
                                            .foregroundStyle(.green)
                                    }
                                }
                            }
                            
                            // Warning threshold
                            if let capacity = chartEntries.first?.tankCapacity {
                                RuleMark(y: .value("Warnung", capacity * 0.2))
                                    .foregroundStyle(.red.opacity(0.5))
                                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                                    .annotation(position: .trailing, alignment: .leading) {
                                        Text("20%")
                                            .font(.caption2)
                                            .foregroundStyle(.red)
                                    }
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { value in
                                AxisValueLabel {
                                    if let liters = value.as(Double.self) {
                                        Text("\(Int(liters))L")
                                            .font(.caption2)
                                    }
                                }
                                AxisGridLine()
                            }
                        }
                        .chartXAxis {
                            AxisMarks { value in
                                AxisValueLabel(format: .dateTime.month(.abbreviated).year(.twoDigits))
                                AxisGridLine()
                            }
                        }
                        .frame(height: 250)
                    }
                }
                
                // Stats Cards
                let refills = property.oilLevelEntries.filter { $0.wasRefilled }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    if let avg = averageConsumption {
                        StatCard(
                            title: "Verbrauch / Monat",
                            value: "\(Int(avg)) Liter",
                            icon: "flame.fill",
                            color: .orange
                        )
                    }

                    if let emptyDate = estimatedEmptyDate {
                        StatCard(
                            title: "Voraussichtlich leer",
                            value: emptyDate.formatted(date: .abbreviated, time: .omitted),
                            icon: "calendar.badge.exclamationmark",
                            color: .red
                        )
                    }

                    if !refills.isEmpty {
                        StatCard(
                            title: "Nachfüllungen",
                            value: "\(refills.count)",
                            icon: "arrow.up.circle.fill",
                            color: .green
                        )
                    }
                }
                
                // Entry History
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Verlauf")
                            .font(.headline)
                        
                        ForEach(sortedEntries) { entry in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(entry.wasRefilled ? Color.green.opacity(0.15) : Color.blue.opacity(0.15))
                                        .frame(width: 36, height: 36)
                                    
                                    Image(systemName: entry.wasRefilled ? "arrow.up.circle.fill" : "drop.fill")
                                        .font(.system(size: 16))
                                        .foregroundStyle(entry.wasRefilled ? .green : .blue)
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text("\(Int(entry.levelInLiters)) Liter")
                                            .fontWeight(.medium)
                                        
                                        Text("(\(Int(entry.fillPercentage))%)")
                                            .foregroundStyle(.secondary)
                                        
                                        if entry.wasRefilled {
                                            Label("+\(Int(entry.refilledAmount)) L nachgefüllt", systemImage: "plus.circle.fill")
                                                .font(.caption)
                                                .foregroundStyle(.green)
                                        }
                                    }
                                    
                                    HStack {
                                        Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        
                                        if !entry.notes.isEmpty {
                                            Text("• \(entry.notes)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                                .lineLimit(1)
                                        }
                                    }
                                }
                                
                                Spacer()
                                
                                // Mini gauge
                                GaugeView(percentage: entry.fillPercentage)
                                    .frame(width: 32, height: 32)
                                
                                Button(role: .destructive) {
                                    entryToDelete = entry
                                    showDeleteAlert = true
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption)
                                }
                                .buttonStyle(.borderless)
                                .foregroundStyle(.red.opacity(0.6))
                            }
                            .padding(.vertical, 4)
                            
                            if entry.id != sortedEntries.last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }
    
    private func deleteEntry(_ entry: OilLevelEntry) {
        property.oilLevelEntries.removeAll { $0.id == entry.id }
        modelContext.delete(entry)
    }
}

// MARK: - Add Oil Level Entry

struct AddOilLevelEntryView: View {
    @Environment(\.dismiss) private var dismiss
    let property: Property
    var onSave: (OilLevelEntry) -> Void
    
    @State private var date = Date.now
    @State private var levelString = ""
    @State private var capacityString = "3000"
    @State private var notes = ""
    @State private var wasRefilled = false
    @State private var refilledAmountString = ""
    @State private var showCapacityError = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Abbrechen") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Text("Neuer Ölstand-Eintrag")
                    .font(.headline)
                
                Spacer()
                
                Button("Speichern") { save() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(levelString.isEmpty)
            }
            .padding()
            .background(.bar)
            
            Divider()
            
            ScrollView {
                VStack(spacing: 16) {
                    GroupBox {
                        VStack(spacing: 12) {
                            LabeledContent("Datum") {
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .labelsHidden()
                            }
                            
                            LabeledContent("Ölstand (Liter)") {
                                TextField("z.B. 1500", text: $levelString)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 150)
                            }
                            
                            LabeledContent("Tankkapazität (Liter)") {
                                TextField("z.B. 3000", text: $capacityString)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 150)
                            }
                        }
                    } label: {
                        Label("Messdaten", systemImage: "fuelpump.fill")
                            .font(.headline)
                    }
                    
                    GroupBox {
                        VStack(spacing: 12) {
                            Toggle("Nachgefüllt?", isOn: $wasRefilled)
                            
                            if wasRefilled {
                                LabeledContent("Nachgefüllte Menge (Liter)") {
                                    TextField("z.B. 2000", text: $refilledAmountString)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 150)
                                }
                            }
                        }
                    } label: {
                        Label("Nachfüllung", systemImage: "arrow.up.circle.fill")
                            .font(.headline)
                    }
                    
                    GroupBox {
                        TextField("Optionale Notizen…", text: $notes, axis: .vertical)
                            .lineLimit(3...5)
                    } label: {
                        Label("Notizen", systemImage: "note.text")
                            .font(.headline)
                    }
                    
                    // Preview
                    if let level = Double(levelString.replacingOccurrences(of: ",", with: ".")),
                       let capacity = Double(capacityString.replacingOccurrences(of: ",", with: ".")) {
                        let percentage = min((level / capacity) * 100, 100)
                        GroupBox {
                            HStack {
                                GaugeView(percentage: percentage)
                                    .frame(width: 56, height: 56)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(Int(percentage))% gefüllt")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                    Text("\(Int(level)) von \(Int(capacity)) Liter")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                            }
                        } label: {
                            Label("Vorschau", systemImage: "eye")
                                .font(.headline)
                        }
                    }
                }
                .padding()
            }
        }

        // MEDIUM-04: Warn when oil level exceeds tank capacity
        .alert("Ungültiger Wert", isPresented: $showCapacityError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Der Ölstand darf die Tankkapazität nicht überschreiten.")
        }
        .onAppear {
            // Use last known capacity
            if let lastEntry = property.oilLevelEntries.sorted(by: { $0.date > $1.date }).first {
                capacityString = String(Int(lastEntry.tankCapacity))
            }
        }
    }
    
    private func save() {
        let level = Double(levelString.replacingOccurrences(of: ",", with: ".")) ?? 0
        let capacity = Double(capacityString.replacingOccurrences(of: ",", with: ".")) ?? 3000

        // MEDIUM-04: Reject entries where level exceeds tank capacity
        guard level <= capacity else {
            showCapacityError = true
            return
        }

        let refilled = Double(refilledAmountString.replacingOccurrences(of: ",", with: ".")) ?? 0

        let entry = OilLevelEntry(
            date: date,
            levelInLiters: level,
            tankCapacity: capacity,
            notes: notes,
            wasRefilled: wasRefilled,
            refilledAmount: refilled
        )
        
        onSave(entry)
        dismiss()
    }
}
