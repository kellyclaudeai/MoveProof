//
//  PricingView.swift
//  MoveProof
//
//  Story 2.3: Onboarding Pricing Screen
//  Created: 2026-02-28
//

import SwiftUI

struct PricingView: View {
    @Environment(PaywallService.self) private var paywallService
    var onStartFree: () -> Void
    var onGoPro: () -> Void
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header with title
                header
                
                // Content area with pricing cards
                ScrollView {
                    VStack(spacing: 20) {
                        // Free Tier Card
                        freeTierCard
                        
                        // Pro Tier Card
                        proTierCard
                    }
                    .padding(.top, 20)
                    .padding(.horizontal, 24)
                }
                
                Spacer(minLength: 0)
                
                // Bottom action buttons
                bottomActions
            }
        }
        .background(Color.white)
    }
    
    // MARK: - Header
    
    private var header: some View {
        Text("Choose Your Plan")
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255)) // Gray 900
            .padding(.horizontal, 24)
            .padding(.top, 48)
            .padding(.bottom, 20)
    }
    
    // MARK: - Free Tier Card
    
    private var freeTierCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Badge and Title
            VStack(alignment: .leading, spacing: 8) {
                // FREE Badge
                Text("FREE")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 55/255, green: 65/255, blue: 81/255)) // Gray 700
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color(red: 243/255, green: 244/255, blue: 246/255)) // Gray 100
                    .cornerRadius(6)
                
                // Title
                Text("Free")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255)) // Gray 900
            }
            
            // Features
            VStack(alignment: .leading, spacing: 12) {
                featureRow(text: "5 total scans", color: Color(red: 55/255, green: 65/255, blue: 81/255))
                featureRow(text: "Full clause analysis", color: Color(red: 55/255, green: 65/255, blue: 81/255))
                featureRow(text: "Risk flagging", color: Color(red: 55/255, green: 65/255, blue: 81/255))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(red: 229/255, green: 231/255, blue: 235/255), lineWidth: 2) // Gray 200
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Free tier, 5 total scans, full clause analysis, risk flagging")
    }
    
    // MARK: - Pro Tier Card
    
    private var proTierCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Badge and Title
            VStack(alignment: .leading, spacing: 8) {
                // PRO Badge
                Text("PRO")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(6)
                
                // Title and Pricing
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pro — $9.99")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("One-time purchase")
                        .font(.callout)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            // Features
            VStack(alignment: .leading, spacing: 12) {
                featureRow(text: "Unlimited scans", color: .white)
                featureRow(text: "Save unlimited leases", color: .white)
                featureRow(text: "iCloud sync", color: .white)
                featureRow(text: "Export PDF reports", color: .white)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 37/255, green: 99/255, blue: 235/255), // Blue 600
                    Color(red: 29/255, green: 78/255, blue: 216/255)  // Blue 700
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Pro tier, $9.99 one-time purchase, unlimited scans, save unlimited leases, iCloud sync, export PDF reports")
    }
    
    // MARK: - Feature Row
    
    private func featureRow(text: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(color.opacity(color == .white ? 1.0 : 0.7))
            
            Text(text)
                .font(.body)
                .foregroundColor(color)
        }
    }
    
    // MARK: - Bottom Actions
    
    private var bottomActions: some View {
        VStack(spacing: 12) {
            // Go Pro button
            Button(action: onGoPro) {
                Text("Go Pro — $9.99")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600
                    .cornerRadius(12)
            }
            .padding(.horizontal, 24)
            .accessibilityLabel("Go Pro button")
            .accessibilityHint("Upgrades to Pro tier for $9.99")
            
            // Start Free button
            Button(action: onStartFree) {
                Text("Start with Free Tier")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(red: 55/255, green: 65/255, blue: 81/255)) // Gray 700
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(red: 209/255, green: 213/255, blue: 219/255), lineWidth: 2) // Gray border
                    )
            }
            .padding(.horizontal, 24)
            .accessibilityLabel("Start with Free Tier button")
            .accessibilityHint("Continue with free tier, 5 scans included")
            
            // Page indicator (4 dots, third selected)
            HStack(spacing: 8) {
                ForEach(0..<2, id: \.self) { _ in
                    Circle()
                        .fill(Color(red: 209/255, green: 213/255, blue: 219/255)) // Gray 300
                        .frame(width: 8, height: 8)
                }
                
                Circle()
                    .fill(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600 (selected - page 3)
                    .frame(width: 8, height: 8)
                
                Circle()
                    .fill(Color(red: 209/255, green: 213/255, blue: 219/255)) // Gray 300
                    .frame(width: 8, height: 8)
            }
            .padding(.bottom, 24)
        }
    }
}

// MARK: - Preview

#Preview {
    PricingView(
        onStartFree: {
            print("Start Free tapped")
        },
        onGoPro: {
            print("Go Pro tapped")
        }
    )
    .environment(PaywallService())
}
