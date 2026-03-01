//
//  PaywallView.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 7.1: Paywall UI (3-Tier Pricing)
//  Enhanced by Story 7.2: StoreKit 2 Purchase Flow
//

import SwiftUI
import StoreKit

/// Full paywall with 3-tier pricing (Annual, Monthly, Lifetime)
/// Displayed when user reaches free tier limit or taps Pro upgrade
struct PaywallView: View {
    @Environment(PaywallService.self) private var paywallService
    @Environment(\.dismiss) private var dismiss
    
    /// Whether this paywall is blocking (no dismiss allowed)
    let isBlocking: Bool
    
    @State private var isLoading = false
    @State private var isPurchasing = false
    @State private var selectedProductID: String?
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var errorType: ErrorType = .generic
    @State private var showingSuccess = false
    @State private var showingRestoreToast = false
    @State private var failedProduct: Product?
    
    enum ErrorType {
        case generic
        case pending
        case retryable
        case restoreFailed
    }
    
    init(isBlocking: Bool = false) {
        self.isBlocking = isBlocking
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    headerSection
                        .padding(.horizontal, 24)
                        .padding(.top, 48)
                        .padding(.bottom, 32)
                    
                    // Pricing cards
                    pricingCardsSection
                        .padding(.horizontal, 16)
                        .padding(.bottom, 32)
                    
                    // Feature list
                    featureListSection
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                    
                    // Footer
                    footerSection
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isBlocking {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .alert(alertTitle, isPresented: $showingError) {
                switch errorType {
                case .retryable:
                    Button("Try Again") {
                        if let product = failedProduct {
                            purchaseProduct(product)
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                case .restoreFailed:
                    Button("Try Again") {
                        restorePurchases()
                    }
                    Button("Cancel", role: .cancel) {}
                case .pending:
                    Button("OK", role: .cancel) {}
                case .generic:
                    Button("OK", role: .cancel) {}
                }
            } message: {
                Text(errorMessage)
            }
            .alert("Success", isPresented: $showingSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("🎉 Pro unlocked!")
            }
        }
        .overlay(alignment: .top) {
            // Success toast for restore purchases (Story 7.3)
            if showingRestoreToast {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("✓ Purchases restored")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                .padding(.top, 60)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut, value: showingRestoreToast)
        .task {
            await loadProducts()
        }
    }
    
    // MARK: - Computed Properties
    
    private var alertTitle: String {
        switch errorType {
        case .retryable:
            return "Purchase Failed"
        case .restoreFailed:
            return "Restore Failed"
        case .pending:
            return "Purchase Pending"
        case .generic:
            return "Error"
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Unlock Unlimited Scans")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
            
            Text("Choose the plan that works for you")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Unlock unlimited scans. Choose the plan that works for you.")
    }
    
    // MARK: - Pricing Cards Section
    
    private var pricingCardsSection: some View {
        VStack(spacing: 16) {
            if isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
            } else {
                // Annual (Hero)
                if let annualProduct = getProduct(containing: "annual") {
                    annualCard(product: annualProduct)
                }
                
                // Monthly
                if let monthlyProduct = getProduct(containing: "monthly") {
                    monthlyCard(product: monthlyProduct)
                }
                
                // Lifetime
                if let lifetimeProduct = getProduct(containing: "lifetime") {
                    lifetimeCard(product: lifetimeProduct)
                }
            }
        }
    }
    
    // MARK: - Annual Card (Hero)
    
    private func annualCard(product: Product) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Best Value Badge
            HStack {
                Spacer()
                Text("BEST VALUE")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.orange)
                    )
            }
            
            // Plan name
            Text("Annual")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            
            // Price
            Text(product.displayPrice)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
            
            // Equivalent monthly price
            if let yearlyPrice = extractPrice(from: product.displayPrice) {
                let monthlyEquivalent = yearlyPrice / 12.0
                Text(String(format: "$%.2f/month", monthlyEquivalent))
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.8))
            }
            
            // Most popular badge
            HStack(spacing: 6) {
                Text("⭐")
                    .font(.body)
                Text("Most popular")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.orange.opacity(0.9))
            }
            .padding(.top, 4)
            
            // CTA Button
            Button {
                purchaseProduct(product)
            } label: {
                if isPurchasing && selectedProductID == product.id {
                    HStack(spacing: 8) {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.blue)
                        Text("Processing...")
                            .font(.headline)
                            .foregroundStyle(.blue)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                } else {
                    Text("Start Annual Plan")
                        .font(.headline)
                        .foregroundStyle(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isPurchasing)
            .accessibilityLabel(isPurchasing && selectedProductID == product.id ? "Processing purchase" : "Start Annual Plan")
        }
        .padding(24)
        .background(
            LinearGradient(
                colors: [Color.blue, Color.blue.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.orange, lineWidth: 3)
        )
        .shadow(color: Color.blue.opacity(0.25), radius: 12, x: 0, y: 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Annual plan, \(product.displayPrice) per year, best value, most popular")
    }
    
    // MARK: - Monthly Card
    
    private func monthlyCard(product: Product) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Plan name
            Text("Monthly")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
            
            // Price
            Text(product.displayPrice)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.primary)
            
            // Description
            Text("Billed monthly, cancel anytime")
                .font(.callout)
                .foregroundStyle(.secondary)
            
            // CTA Button
            Button {
                purchaseProduct(product)
            } label: {
                if isPurchasing && selectedProductID == product.id {
                    HStack(spacing: 8) {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.primary)
                        Text("Processing...")
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                } else {
                    Text("Start Monthly Plan")
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                }
            }
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isPurchasing)
            .accessibilityLabel(isPurchasing && selectedProductID == product.id ? "Processing purchase" : "Start Monthly Plan")
        }
        .padding(24)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(.systemGray4), lineWidth: 2)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Monthly plan, \(product.displayPrice) per month, billed monthly")
    }
    
    // MARK: - Lifetime Card
    
    private func lifetimeCard(product: Product) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Plan name
            Text("Lifetime")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
            
            // Price
            Text(product.displayPrice)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.primary)
            
            // Description
            Text("One-time purchase, yours forever")
                .font(.callout)
                .foregroundStyle(.secondary)
            
            // Recommendation
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.body)
                Text("Best for frequent movers")
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(.green)
            }
            .padding(.top, 4)
            
            // CTA Button
            Button {
                purchaseProduct(product)
            } label: {
                if isPurchasing && selectedProductID == product.id {
                    HStack(spacing: 8) {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.primary)
                        Text("Processing...")
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                } else {
                    Text("Buy Lifetime Access")
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                }
            }
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .disabled(isPurchasing)
            .accessibilityLabel(isPurchasing && selectedProductID == product.id ? "Processing purchase" : "Buy Lifetime Access")
        }
        .padding(24)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(.systemGray4), lineWidth: 2)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Lifetime plan, \(product.displayPrice) one-time purchase, best for frequent movers")
    }
    
    // MARK: - Feature List Section
    
    private var featureListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("All plans include:")
                .font(.headline)
                .foregroundStyle(.primary)
            
            VStack(alignment: .leading, spacing: 12) {
                FeatureRow(text: "Unlimited lease scans")
                FeatureRow(text: "Save unlimited leases")
                FeatureRow(text: "iCloud sync across devices")
                FeatureRow(text: "Export full reports as PDF")
                FeatureRow(text: "Early access to new features")
            }
        }
    }
    
    // MARK: - Footer Section
    
    private var footerSection: some View {
        VStack(spacing: 16) {
            // Restore Purchases Button
            Button {
                restorePurchases()
            } label: {
                if isPurchasing && selectedProductID == nil {
                    HStack(spacing: 6) {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .scaleEffect(0.8)
                            .tint(.blue)
                        Text("Restoring...")
                            .font(.callout)
                            .foregroundStyle(.blue)
                    }
                } else {
                    Text("Restore Purchases")
                        .font(.callout)
                        .foregroundStyle(.blue)
                }
            }
            .disabled(isPurchasing)
            .accessibilityLabel(isPurchasing && selectedProductID == nil ? "Restoring purchases" : "Restore Purchases")
            
            // Legal Links
            HStack(spacing: 8) {
                Button {
                    // TODO: Open Terms of Service
                } label: {
                    Text("Terms of Service")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                
                Text("•")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                
                Button {
                    // TODO: Open Privacy Policy
                } label: {
                    Text("Privacy Policy")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    /// Load products from StoreKit
    private func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await paywallService.loadProducts()
        } catch {
            errorMessage = "Failed to load products. Please try again."
            showingError = true
        }
    }
    
    /// Get product containing specific string in ID
    private func getProduct(containing substring: String) -> Product? {
        paywallService.availableProducts.first { product in
            product.id.lowercased().contains(substring.lowercased())
        }
    }
    
    /// Extract numeric price from display string (e.g., "$19.99" -> 19.99)
    private func extractPrice(from displayPrice: String) -> Double? {
        let cleanedString = displayPrice.replacingOccurrences(of: "[^0-9.]", with: "", options: .regularExpression)
        return Double(cleanedString)
    }
    
    /// Purchase selected product
    private func purchaseProduct(_ product: Product) {
        selectedProductID = product.id
        isPurchasing = true
        failedProduct = product
        
        // Announce purchase start for VoiceOver
        UIAccessibility.post(notification: .announcement, argument: "Processing purchase")
        
        Task {
            do {
                let result = try await paywallService.purchase(product)
                
                await MainActor.run {
                    isPurchasing = false
                    selectedProductID = nil
                    
                    switch result {
                    case .success:
                        // Success feedback
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                        
                        // Announce success for VoiceOver
                        UIAccessibility.post(notification: .announcement, argument: "Purchase successful! Pro unlocked!")
                        
                        // Show success toast
                        showingSuccess = true
                        
                        // Dismiss after short delay to show toast
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                        
                    case .userCancelled:
                        // User cancelled - no action needed
                        // Announce cancellation for VoiceOver
                        UIAccessibility.post(notification: .announcement, argument: "Purchase cancelled")
                        
                    case .pending:
                        // Purchase pending parental approval
                        errorType = .pending
                        errorMessage = "Purchase pending parental approval. You'll receive Pro access once approved."
                        showingError = true
                        
                        // Announce pending status for VoiceOver
                        UIAccessibility.post(notification: .announcement, argument: errorMessage)
                    }
                }
            } catch {
                await MainActor.run {
                    isPurchasing = false
                    selectedProductID = nil
                    
                    // Determine error type
                    if let paywallError = error as? PaywallError {
                        switch paywallError {
                        case .verificationFailed:
                            errorType = .generic
                            errorMessage = "Could not verify purchase. Please contact support."
                        case .purchaseFailed(let underlyingError):
                            errorType = .retryable
                            errorMessage = "Unable to complete purchase. Please try again.\n\nError: \(underlyingError.localizedDescription)"
                        default:
                            errorType = .retryable
                            errorMessage = "Purchase failed. Please try again."
                        }
                    } else {
                        errorType = .retryable
                        errorMessage = "Unable to complete purchase. Please try again."
                    }
                    
                    showingError = true
                    
                    // Haptic feedback for error
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.error)
                    
                    // Announce error for VoiceOver
                    UIAccessibility.post(notification: .announcement, argument: "Purchase failed: \(errorMessage)")
                }
            }
        }
    }
    
    /// Restore previous purchases
    private func restorePurchases() {
        isPurchasing = true
        
        // Announce restore start for VoiceOver
        UIAccessibility.post(notification: .announcement, argument: "Restoring purchases")
        
        Task {
            do {
                try await paywallService.restorePurchases()
                
                await MainActor.run {
                    isPurchasing = false
                    
                    // If restore succeeded and user has Pro, dismiss paywall
                    if paywallService.isPro {
                        // Success feedback (Story 7.3)
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                        
                        // Announce success for VoiceOver
                        UIAccessibility.post(notification: .announcement, argument: "Purchases restored successfully")
                        
                        // Show success toast (Story 7.3)
                        showingRestoreToast = true
                        
                        // Hide toast and dismiss after 2 seconds
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            showingRestoreToast = false
                            dismiss()
                        }
                    } else {
                        // No purchases found (Story 7.3)
                        errorType = .generic
                        errorMessage = "You haven't purchased MoveProof Pro yet."
                        showingError = true
                        
                        // Announce for VoiceOver
                        UIAccessibility.post(notification: .announcement, argument: errorMessage)
                    }
                }
            } catch {
                await MainActor.run {
                    isPurchasing = false
                    errorType = .restoreFailed
                    errorMessage = "Unable to restore purchases. Check your internet connection and try again."
                    showingError = true
                    
                    // Haptic feedback for error
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.error)
                    
                    // Announce error for VoiceOver
                    UIAccessibility.post(notification: .announcement, argument: "Restore failed: \(errorMessage)")
                }
            }
        }
    }
}

// MARK: - Feature Row Component

private struct FeatureRow: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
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

#Preview("Paywall") {
    PaywallView()
        .environment(PaywallService())
}

#Preview("Blocking Paywall") {
    PaywallView(isBlocking: true)
        .environment(PaywallService())
}
