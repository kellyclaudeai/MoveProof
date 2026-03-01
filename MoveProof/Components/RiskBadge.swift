import SwiftUI

struct RiskBadge: View {
    let riskLevel: FlaggedClause.RiskLevel
    let size: BadgeSize
    
    init(riskLevel: FlaggedClause.RiskLevel, size: BadgeSize = .medium) {
        self.riskLevel = riskLevel
        self.size = size
    }
    
    enum BadgeSize {
        case large
        case medium
        case small
        
        var height: CGFloat {
            switch self {
            case .large: return 40
            case .medium: return 28
            case .small: return 20
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .large: return 16
            case .medium: return 12
            case .small: return 8
            }
        }
        
        var verticalPadding: CGFloat {
            switch self {
            case .large: return 8
            case .medium: return 6
            case .small: return 4
            }
        }
        
        var iconSize: CGFloat {
            switch self {
            case .large: return 20
            case .medium: return 16
            case .small: return 12
            }
        }
        
        var font: Font {
            switch self {
            case .large: return .callout
            case .medium: return .footnote
            case .small: return .caption
            }
        }
        
        var cornerRadius: CGFloat {
            switch self {
            case .large: return 10
            case .medium: return 8
            case .small: return 6
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: riskLevel.icon)
                .font(.system(size: size.iconSize))
                .foregroundStyle(textColor)
            
            Text(riskLevel.label)
                .font(size.font)
                .fontWeight(.semibold)
                .foregroundStyle(textColor)
        }
        .padding(.horizontal, size.horizontalPadding)
        .padding(.vertical, size.verticalPadding)
        .frame(height: size.height)
        .background(backgroundColor)
        .cornerRadius(size.cornerRadius)
    }
    
    // MARK: - Colors
    
    private var backgroundColor: Color {
        riskLevel.color.opacity(0.1)
    }
    
    private var textColor: Color {
        switch riskLevel {
        case .high:
            return Color(red: 0.725, green: 0.11, blue: 0.11) // Red 700 (#B91C1C)
        case .medium:
            return Color(red: 0.706, green: 0.322, blue: 0.035) // Amber 700 (#B45309)
        case .low:
            return Color(red: 0.082, green: 0.502, blue: 0.239) // Emerald 700 (#15803D)
        }
    }
}

// MARK: - Previews

#Preview("All Risk Levels - Large") {
    VStack(spacing: 16) {
        RiskBadge(riskLevel: .high, size: .large)
        RiskBadge(riskLevel: .medium, size: .large)
        RiskBadge(riskLevel: .low, size: .large)
    }
    .padding()
}

#Preview("All Risk Levels - Medium") {
    VStack(spacing: 16) {
        RiskBadge(riskLevel: .high, size: .medium)
        RiskBadge(riskLevel: .medium, size: .medium)
        RiskBadge(riskLevel: .low, size: .medium)
    }
    .padding()
}

#Preview("All Risk Levels - Small") {
    VStack(spacing: 16) {
        RiskBadge(riskLevel: .high, size: .small)
        RiskBadge(riskLevel: .medium, size: .small)
        RiskBadge(riskLevel: .low, size: .small)
    }
    .padding()
}

#Preview("All Sizes - High Risk") {
    VStack(alignment: .leading, spacing: 16) {
        RiskBadge(riskLevel: .high, size: .large)
        RiskBadge(riskLevel: .high, size: .medium)
        RiskBadge(riskLevel: .high, size: .small)
    }
    .padding()
}

#Preview("All Variants (9 Total)") {
    VStack(spacing: 20) {
        VStack(alignment: .leading, spacing: 12) {
            Text("Large")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 12) {
                RiskBadge(riskLevel: .high, size: .large)
                RiskBadge(riskLevel: .medium, size: .large)
                RiskBadge(riskLevel: .low, size: .large)
            }
        }
        
        VStack(alignment: .leading, spacing: 12) {
            Text("Medium")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 12) {
                RiskBadge(riskLevel: .high, size: .medium)
                RiskBadge(riskLevel: .medium, size: .medium)
                RiskBadge(riskLevel: .low, size: .medium)
            }
        }
        
        VStack(alignment: .leading, spacing: 12) {
            Text("Small")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 12) {
                RiskBadge(riskLevel: .high, size: .small)
                RiskBadge(riskLevel: .medium, size: .small)
                RiskBadge(riskLevel: .low, size: .small)
            }
        }
    }
    .padding()
}
