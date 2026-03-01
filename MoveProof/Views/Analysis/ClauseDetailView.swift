import SwiftUI

struct ClauseDetailView: View {
    let clause: FlaggedClause
    @Environment(\.dismiss) private var dismiss
    @State private var showCopiedToast = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Risk badge (16pt below handle)
                    RiskBadge(riskLevel: clause.riskLevel, size: .medium)
                        .padding(.top, 16)
                    
                    // Clause title (12pt below badge)
                    Text(clauseTitle)
                        .font(.title2) // 22pt bold
                        .fontWeight(.bold)
                        .foregroundStyle(Color(.label)) // Gray 900
                        .fixedSize(horizontal: false, vertical: true)
                    
                    // Section 1: Original Text
                    originalTextSection
                    
                    // Section 2: Plain-English Summary
                    summarySection
                    
                    // Section 3: Why This Is Risky
                    riskExplanationSection
                    
                    // Section 4: Negotiation Guidance
                    negotiationGuidanceSection
                    
                    // Copy Email Template button
                    copyEmailButton
                }
                .padding(.horizontal, 20) // All sections have 20pt horizontal padding
                .padding(.bottom, 32)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6)) // Gray 400
                    }
                }
            }
            .overlay(alignment: .top) {
                if showCopiedToast {
                    toastView
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(1)
                }
            }
        }
        .presentationDetents([.medium, .large]) // Expandable sheet
        .presentationDragIndicator(.visible) // Drag handle (iOS native)
    }
    
    // MARK: - Section 1: Original Text
    
    private var originalTextSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            Text("Original Clause")
                .font(.headline)
                .foregroundStyle(Color(.label)) // Gray 900
            
            // Text block
            Text(clause.originalText)
                .font(.body)
                .fontDesign(.monospaced) // SF Mono monospaced
                .foregroundStyle(Color(.label).opacity(0.9)) // Gray 800
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6)) // Gray 50 background
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color(.systemGray4), lineWidth: 1) // 1pt gray border
                )
                .cornerRadius(12)
        }
    }
    
    // MARK: - Section 2: Plain-English Summary
    
    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header (24pt top spacing handled by parent VStack)
            Text("What This Means")
                .font(.headline)
                .foregroundStyle(Color(.label)) // Gray 900
            
            // Summary text
            Text(clause.summary)
                .font(.body)
                .foregroundStyle(Color(.label).opacity(0.85)) // Gray 700
                .lineSpacing(1.4) // Line height 1.4
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    
    // MARK: - Section 3: Why This Is Risky
    
    private var riskExplanationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            Text("Why This Is Risky")
                .font(.headline)
                .foregroundStyle(riskHeaderColor) // Red 700 color
            
            // Callout box
            HStack(alignment: .top, spacing: 12) {
                // Icon
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(riskIconColor) // Red 600
                
                // Risk explanation text
                Text(riskExplanation)
                    .font(.body)
                    .foregroundStyle(riskTextColor) // Red 900
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(riskBackgroundColor) // Red 50 background
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(riskBorderColor, lineWidth: 2) // 2pt Red 200 border
            )
            .cornerRadius(12)
        }
    }
    
    // MARK: - Section 4: Negotiation Guidance
    
    private var negotiationGuidanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            Text("What to Negotiate")
                .font(.headline)
                .foregroundStyle(Color(red: 0.145, green: 0.388, blue: 0.933)) // Blue 600
            
            // Guidance card
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(guidanceSteps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(index + 1).")
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color(red: 0.047, green: 0.161, blue: 0.369)) // Blue 900
                        
                        Text(step)
                            .font(.body)
                            .foregroundStyle(Color(red: 0.047, green: 0.161, blue: 0.369)) // Blue 900
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(red: 0.937, green: 0.953, blue: 1.0)) // Blue 50
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color(red: 0.749, green: 0.839, blue: 0.984), lineWidth: 2) // Blue 200 border
            )
            .cornerRadius(12)
        }
    }
    
    // MARK: - Copy Email Template Button
    
    private var copyEmailButton: some View {
        Button {
            copyEmailTemplate()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "doc.on.clipboard")
                    .font(.system(size: 16))
                
                Text("Copy Email Template")
                    .font(.headline)
            }
            .foregroundStyle(Color.accentColor) // Blue text
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color(.systemBackground)) // White background
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color(red: 0.675, green: 0.812, blue: 0.969), lineWidth: 2) // Blue 300 border
            )
            .cornerRadius(12)
        }
    }
    
    // MARK: - Toast View
    
    private var toastView: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            
            Text("Copied to clipboard")
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            Color(.systemBackground)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
        )
        .cornerRadius(12)
        .padding(.top, 60) // Below navigation bar
    }
    
    // MARK: - Helper Properties
    
    private var clauseTitle: String {
        let text = clause.originalText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Try to extract first sentence (up to first period)
        if let firstSentence = text.components(separatedBy: ".").first?.trimmingCharacters(in: .whitespaces) {
            if firstSentence.count <= 60 {
                return firstSentence
            }
        }
        
        // Fallback: truncate to 60 chars with ellipsis
        if text.count > 60 {
            return String(text.prefix(60)) + "..."
        }
        
        return text
    }
    
    private var riskExplanation: String {
        // Generate risk explanation based on risk level and context
        // For MVP, we'll use a template based on risk level
        // In production, this would come from the AI analysis
        switch clause.riskLevel {
        case .high:
            return "This clause poses significant risk to your rights as a tenant and could lead to unexpected financial burden or legal complications."
        case .medium:
            return "This clause has some potential drawbacks that you should be aware of and may want to negotiate to better protect your interests."
        case .low:
            return "While this clause is generally standard, understanding its implications helps you know your rights and responsibilities."
        }
    }
    
    private var guidanceSteps: [String] {
        // Split negotiation guidance by newlines or periods
        let guidance = clause.negotiationGuidance
        
        // First try splitting by newlines (if guidance is already formatted as steps)
        let lines = guidance.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        if lines.count > 1 {
            return lines
        }
        
        // Fallback: split by periods for single-paragraph guidance
        let sentences = guidance.components(separatedBy: ". ")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { $0.hasSuffix(".") ? String($0.dropLast()) : $0 }
        
        return sentences.isEmpty ? [guidance] : sentences
    }
    
    // MARK: - Risk Level Colors
    
    private var riskHeaderColor: Color {
        switch clause.riskLevel {
        case .high:
            return Color(red: 0.725, green: 0.11, blue: 0.11) // Red 700
        case .medium:
            return Color(red: 0.706, green: 0.322, blue: 0.035) // Amber 700
        case .low:
            return Color(red: 0.082, green: 0.502, blue: 0.239) // Emerald 700
        }
    }
    
    private var riskIconColor: Color {
        switch clause.riskLevel {
        case .high:
            return Color(red: 0.863, green: 0.2, blue: 0.271) // Red 600
        case .medium:
            return Color(red: 0.851, green: 0.549, blue: 0.122) // Amber 600
        case .low:
            return Color(red: 0.133, green: 0.596, blue: 0.325) // Emerald 600
        }
    }
    
    private var riskTextColor: Color {
        switch clause.riskLevel {
        case .high:
            return Color(red: 0.478, green: 0.039, blue: 0.098) // Red 900
        case .medium:
            return Color(red: 0.471, green: 0.188, blue: 0.012) // Amber 900
        case .low:
            return Color(red: 0.047, green: 0.325, blue: 0.153) // Emerald 900
        }
    }
    
    private var riskBackgroundColor: Color {
        switch clause.riskLevel {
        case .high:
            return Color(red: 0.996, green: 0.941, blue: 0.945) // Red 50
        case .medium:
            return Color(red: 1.0, green: 0.976, blue: 0.922) // Amber 50
        case .low:
            return Color(red: 0.937, green: 0.984, blue: 0.957) // Emerald 50
        }
    }
    
    private var riskBorderColor: Color {
        switch clause.riskLevel {
        case .high:
            return Color(red: 0.937, green: 0.831, blue: 0.831) // Red 200
        case .medium:
            return Color(red: 0.992, green: 0.914, blue: 0.737) // Amber 200
        case .low:
            return Color(red: 0.655, green: 0.918, blue: 0.773) // Emerald 200
        }
    }
    
    // MARK: - Actions
    
    private func copyEmailTemplate() {
        let emailTemplate = generateEmailTemplate()
        
        // Copy to clipboard
        #if os(iOS)
        UIPasteboard.general.string = emailTemplate
        #endif
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Show toast
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showCopiedToast = true
        }
        
        // Hide toast after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                showCopiedToast = false
            }
        }
    }
    
    private func generateEmailTemplate() -> String {
        """
        Subject: Request to Negotiate Lease Clause
        
        Dear [Landlord Name],
        
        I hope this email finds you well. I've been reviewing the lease agreement for [Property Address], and I had a question about the following clause:
        
        "\(clause.originalText)"
        
        \(clause.negotiationGuidance)
        
        I believe this change would be fair to both parties while protecting my rights as a tenant. Would you be open to discussing this modification?
        
        Thank you for your consideration. I'm excited about the possibility of renting this property and look forward to your response.
        
        Best regards,
        [Your Name]
        """
    }
}

// MARK: - Previews

#Preview("High Risk Clause") {
    ClauseDetailView(clause: .sampleHigh)
}

#Preview("Medium Risk Clause") {
    ClauseDetailView(clause: .sampleMedium)
}

#Preview("Low Risk Clause") {
    ClauseDetailView(clause: .sampleLow)
}
