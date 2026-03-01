import SwiftUI

struct ClauseCard: View {
    let clause: FlaggedClause
    let onTap: () -> Void
    
    init(clause: FlaggedClause, onTap: @escaping () -> Void) {
        self.clause = clause
        self.onTap = onTap
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: 12) {
                // Main content (leading)
                VStack(alignment: .leading, spacing: 8) {
                    // Risk badge (top leading)
                    RiskBadge(riskLevel: clause.riskLevel, size: .small)
                    
                    // Clause title (8pt below badge)
                    Text(clause.title)
                        .font(.headline)
                        .foregroundStyle(Color(.label)) // Gray 900
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    // Summary text (8pt below title)
                    Text(clause.summary)
                        .font(.body)
                        .foregroundStyle(Color(.secondaryLabel)) // Gray 600
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer(minLength: 8)
                
                // Chevron (trailing, vertically centered)
                Image(systemName: "chevron.right")
                    .font(.system(size: 16))
                    .foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6)) // Gray 400
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemBackground)) // White background
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(borderColor, lineWidth: 2)
            )
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(clause.riskLevel.label) clause, \(clause.title), \(clause.summary)")
        .accessibilityHint("Double tap to view details")
    }
    
    // MARK: - Helper Properties
    
    /// Border color varies by risk level (Red 200, Amber 200, Green 200)
    private var borderColor: Color {
        switch clause.riskLevel {
        case .high:
            return Color(red: 0.937, green: 0.831, blue: 0.831) // Red 200 (#FED3D3)
        case .medium:
            return Color(red: 0.992, green: 0.914, blue: 0.737) // Amber 200 (#FDE68A)
        case .low:
            return Color(red: 0.655, green: 0.918, blue: 0.773) // Green 200 (#A7F3D0)
        }
    }
}

// MARK: - Previews

#Preview("High Risk Clause") {
    ClauseCard(clause: .sampleHigh, onTap: {})
        .padding()
}

#Preview("Medium Risk Clause") {
    ClauseCard(clause: .sampleMedium, onTap: {})
        .padding()
}

#Preview("Low Risk Clause") {
    ClauseCard(clause: .sampleLow, onTap: {})
        .padding()
}

#Preview("All Risk Levels") {
    VStack(spacing: 12) {
        ClauseCard(clause: .sampleHigh, onTap: {})
        ClauseCard(clause: .sampleMedium, onTap: {})
        ClauseCard(clause: .sampleLow, onTap: {})
    }
    .padding()
}
