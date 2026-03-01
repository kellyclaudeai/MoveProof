import SwiftUI

/// Empty state view shown when AI analysis finds no risky clauses.
/// Story 4.7: Empty State (No Clauses Flagged)
struct EmptyClauseStateView: View {
    var onDismiss: (() -> Void)?
    
    var body: some View {
        ZStack {
            // Subtle green background tint
            Color.green.opacity(0.05)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // Success icon
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(.green)
                
                VStack(spacing: 12) {
                    // Headline
                    Text("Looks Good!")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(Color(.label))
                    
                    // Reassuring message
                    Text("This page doesn't contain any clauses that require attention. Your lease looks standard for these sections.")
                        .font(.body)
                        .foregroundStyle(Color(.secondaryLabel))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 32)
                }
                
                Spacer()
                
                // Done button (if dismiss action provided)
                if let onDismiss = onDismiss {
                    Button(action: onDismiss) {
                        Text("Done")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 48)
                    .padding(.bottom, 32)
                }
            }
        }
        .accessibilityLabel("No risky clauses found on this page. This is a positive result.")
        .accessibilityHint("All clear! Your lease looks standard for these sections.")
    }
}

// MARK: - Previews

#Preview("Empty Clause State") {
    EmptyClauseStateView(onDismiss: {
        print("Done tapped")
    })
}

#Preview("Empty Clause State (No Button)") {
    EmptyClauseStateView()
}
