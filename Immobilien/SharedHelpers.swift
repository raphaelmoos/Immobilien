import SwiftUI

// MARK: - Shared Helper Views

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
