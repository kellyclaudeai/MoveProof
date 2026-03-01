//
//  HowItWorksView.swift
//  MoveProof
//
//  Story 2.2: Onboarding How It Works Screen
//  Created: 2026-02-28
//

import SwiftUI

struct HowItWorksView: View {
    var onContinue: () -> Void
    var onSkip: () -> Void
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header with title and skip button
                header
                
                // Content area with 3 steps
                ScrollView {
                    VStack(spacing: 32) {
                        // Step 1: Scan
                        stepView(
                            icon: "doc.text.viewfinder",
                            title: "Scan",
                            description: "Photograph any lease page",
                            accessibilityLabel: "Step 1, Scan, Photograph any lease page"
                        )
                        
                        // Step 2: Analyze
                        stepView(
                            icon: "sparkles",
                            title: "Analyze",
                            description: "AI flags risky clauses instantly",
                            accessibilityLabel: "Step 2, Analyze, AI flags risky clauses instantly"
                        )
                        
                        // Step 3: Negotiate
                        stepView(
                            icon: "bubble.left.and.bubble.right",
                            title: "Negotiate",
                            description: "Get talking points for your landlord",
                            accessibilityLabel: "Step 3, Negotiate, Get talking points for your landlord"
                        )
                    }
                    .padding(.top, 20)
                    .padding(.horizontal, 24)
                }
                
                Spacer(minLength: 0)
                
                // Bottom action area
                bottomActions
            }
        }
        .background(Color.white)
    }
    
    // MARK: - Header
    
    private var header: some View {
        ZStack {
            // Title (centered)
            Text("How It Works")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255)) // Gray 900
            
            // Skip button (top trailing)
            HStack {
                Spacer()
                Button(action: onSkip) {
                    Text("Skip")
                        .font(.callout)
                        .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255)) // Gray 500
                }
                .accessibilityLabel("Skip onboarding")
                .accessibilityHint("Skips to home screen")
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 48)
        .padding(.bottom, 20)
    }
    
    // MARK: - Step View
    
    private func stepView(icon: String, title: String, description: String, accessibilityLabel: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            // Icon with circular background
            ZStack {
                Circle()
                    .fill(Color(red: 243/255, green: 244/255, blue: 246/255)) // Gray 100
                    .frame(width: 72, height: 72)
                
                Image(systemName: icon)
                    .font(.system(size: 48))
                    .foregroundColor(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600
            }
            
            // Text content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255)) // Gray 900
                
                Text(description)
                    .font(.callout)
                    .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255)) // Gray 500
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }
    
    // MARK: - Bottom Actions
    
    private var bottomActions: some View {
        VStack(spacing: 16) {
            // Continue button
            Button(action: onContinue) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600
                    .cornerRadius(12)
            }
            .padding(.horizontal, 24)
            .accessibilityLabel("Continue button")
            .accessibilityHint("Advances to next onboarding screen")
            
            // Page indicator (4 dots, second selected)
            HStack(spacing: 8) {
                Circle()
                    .fill(Color(red: 209/255, green: 213/255, blue: 219/255)) // Gray 300
                    .frame(width: 8, height: 8)
                
                Circle()
                    .fill(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600 (selected - page 2)
                    .frame(width: 8, height: 8)
                
                ForEach(0..<2, id: \.self) { _ in
                    Circle()
                        .fill(Color(red: 209/255, green: 213/255, blue: 219/255)) // Gray 300
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.bottom, 24)
        }
    }
}

// MARK: - Preview

#Preview {
    HowItWorksView(
        onContinue: {
            print("Continue tapped")
        },
        onSkip: {
            print("Skip tapped")
        }
    )
}
