//
//  BlockingPaywallView.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 6.2: Free Tier Limit Enforcement (Blocking Paywall)
//  Note: This is a minimal blocking paywall. Story 7.1 will implement the full paywall UI.
//

import SwiftUI

/// Blocking paywall shown when free tier scan limit is reached
/// Non-dismissible until user upgrades to Pro
struct BlockingPaywallView: View {
    @Environment(PaywallService.self) private var paywallService
    @Environment(\.dismiss) private var dismiss
    
    @State private var isPurchasing = false
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var showPaywall = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()
                
                // Icon
                Image(systemName: "lock.doc.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .padding(.bottom, 8)
                
                // Headline (matches Story 6.2 acceptance criteria)
                Text("You've Reached Your Free Scan Limit")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 32)
                    .accessibilityLabel("Free scan limit reached")
                
                // Subheadline (matches Story 6.2 acceptance criteria)
                Text("Upgrade to Pro for unlimited scanning")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .accessibilityHint("Upgrade to Pro to continue scanning")
                
                // Features list
                VStack(alignment: .leading, spacing: 16) {
                    FeatureRow(icon: "infinity", text: "Unlimited lease scans")
                    FeatureRow(icon: "folder", text: "Save unlimited leases")
                    FeatureRow(icon: "icloud", text: "iCloud sync across devices")
                    FeatureRow(icon: "doc.richtext", text: "Export full PDF reports")
                }
                .padding(.horizontal, 48)
                .padding(.top, 24)
                
                Spacer()
                
                // Upgrade button
                Button {
                    upgradeToProPlaceholder()
                } label: {
                    if isPurchasing {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                    } else {
                        Text("Upgrade to Pro")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                    }
                }
                .background(Color.accentColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .disabled(isPurchasing)
                .padding(.horizontal, 32)
                .accessibilityLabel("Upgrade to Pro")
                
                // Restore purchases button
                Button {
                    restorePurchases()
                } label: {
                    Text("Restore Purchases")
                        .font(.callout)
                        .foregroundStyle(.blue)
                }
                .disabled(isPurchasing)
                .padding(.bottom, 32)
                
            }
            .navigationBarBackButtonHidden(true)
            .alert("Purchase Error", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
        // VoiceOver announcement (Story 6.2 acceptance criteria)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Free scan limit reached. Upgrade to Pro to continue scanning.")
        // Present full paywall when user taps "Upgrade to Pro" (Story 7.1)
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(isBlocking: true)
                .environment(paywallService)
        }
    }
    
    // MARK: - Helper Methods
    
    /// Present full paywall (Story 7.1 implementation)
    private func upgradeToProPlaceholder() {
        // Present the full PaywallView with product selection
        // User will be presented with 3-tier pricing (Annual, Monthly, Lifetime)
        showPaywall = true
    }
    
    /// Restore purchases flow (Story 7.3)
    private func restorePurchases() {
        isPurchasing = true
        
        Task {
            do {
                try await paywallService.restorePurchases()
                
                // If restore succeeded and user has Pro, dismiss paywall
                if paywallService.isPro {
                    await MainActor.run {
                        isPurchasing = false
                        dismiss()
                    }
                } else {
                    // No purchases found
                    await MainActor.run {
                        isPurchasing = false
                        errorMessage = "No purchases found. You haven't purchased MoveProof Pro yet."
                        showingError = true
                    }
                }
            } catch {
                await MainActor.run {
                    isPurchasing = false
                    errorMessage = "Unable to restore purchases. Check your internet connection and try again."
                    showingError = true
                }
            }
        }
    }
}

// MARK: - Feature Row Component
private struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(.blue)
                .frame(width: 24)
            
            Text(text)
                .font(.body)
                .foregroundStyle(.primary)
        }
    }
}

// MARK: - Preview
#Preview {
    BlockingPaywallView()
        .environment(PaywallService.shared)
}
