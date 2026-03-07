import SwiftUI

// MARK: - Detail Row

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
        .font(.callout)
    }
}

// MARK: - Financial Summary Card

struct FinancialSummaryCard: View {
    let title: String
    let amount: Double
    let icon: String
    let color: Color
    var showSign: Bool = false
    var isPercentage: Bool = false

    var body: some View {
        GroupBox {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)

                Text(formattedAmount)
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

    private var formattedAmount: String {
        if isPercentage {
            return String(format: "%.2f%%", amount)
        }
        let formatted = amount.formatted(.currency(code: "EUR").locale(Locale(identifier: "de_DE")))
        if showSign {
            return amount >= 0 ? "+\(formatted)" : formatted
        }
        return formatted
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

// MARK: - ExpenseCategory SwiftUI Color

extension ExpenseCategory {
    var swiftUIColor: Color {
        switch color {
        case "red":    return .red
        case "orange": return .orange
        case "yellow": return .yellow
        case "green":  return .green
        case "blue":   return .blue
        case "purple": return .purple
        case "mint":   return .mint
        case "cyan":   return .cyan
        default:       return .gray
        }
    }
}

// MARK: - ReminderCategory + ReminderPriority SwiftUI Colors

extension ReminderCategory {
    var swiftUIColor: Color {
        switch color {
        case "orange": return .orange
        case "red":    return .red
        case "blue":   return .blue
        case "purple": return .purple
        case "green":  return .green
        case "mint":   return .mint
        case "cyan":   return .cyan
        default:       return .gray
        }
    }
}

extension ReminderPriority {
    var swiftUIColor: Color {
        switch color {
        case "green":  return .green
        case "blue":   return .blue
        case "orange": return .orange
        case "red":    return .red
        default:       return .gray
        }
    }
}
