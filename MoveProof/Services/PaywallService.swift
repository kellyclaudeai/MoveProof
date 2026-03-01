import SwiftUI
import StoreKit

/// PaywallService manages StoreKit 2 entitlements and product loading for Pro features
@Observable
@MainActor
final class PaywallService {
    // MARK: - Published State
    
    /// Whether the user has active Pro entitlement
    var isPro: Bool = false
    
    /// Available IAP products fetched from App Store
    var availableProducts: [Product] = []
    
    /// Loading state for async operations
    var isLoading: Bool = false
    
    // MARK: - Product IDs
    
    private let productIDs = [
        "com.kellyclaudeai.moveproof.annual",
        "com.kellyclaudeai.moveproof.monthly",
        "com.kellyclaudeai.moveproof.lifetime"
    ]
    
    // MARK: - Initialization
    
    init() {
        Task {
            await checkEntitlements()
        }
    }
    
    // MARK: - Entitlement Checking
    
    /// Checks current StoreKit 2 entitlements and updates isPro state
    /// Uses Transaction.currentEntitlements to verify active subscriptions or purchases
    func checkEntitlements() async {
        // Iterate through current entitlements
        for await result in Transaction.currentEntitlements {
            // Only process verified transactions
            if case .verified(let transaction) = result {
                // Check if transaction is for any of our Pro products
                if productIDs.contains(transaction.productID) {
                    // Additional check: For subscriptions, verify they're not expired
                    if let expirationDate = transaction.expirationDate,
                       expirationDate < Date() {
                        // Subscription expired
                        continue
                    }
                    
                    // Valid entitlement found
                    isPro = true
                    return
                }
            }
        }
        
        // No valid entitlements found
        isPro = false
    }
    
    // MARK: - Product Loading
    
    /// Fetches available IAP products from App Store Connect
    /// Should be called before displaying paywall
    func loadProducts() async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Fetch products for configured product IDs
            availableProducts = try await Product.products(for: productIDs)
            
            // Sort products: Annual, Monthly, Lifetime (for consistent UI)
            availableProducts.sort { product1, product2 in
                let order = ["annual": 0, "monthly": 1, "lifetime": 2]
                let key1 = product1.id.lowercased()
                let key2 = product2.id.lowercased()
                
                let priority1 = order.first(where: { key1.contains($0.key) })?.value ?? 999
                let priority2 = order.first(where: { key2.contains($0.key) })?.value ?? 999
                
                return priority1 < priority2
            }
        } catch {
            // Re-throw error for caller to handle
            throw PaywallError.productLoadFailed(error)
        }
    }
    
    // MARK: - Purchase Flow
    
    /// Result of a purchase attempt
    enum PurchaseResult {
        case success
        case userCancelled
        case pending
    }
    
    /// Initiates purchase flow for a product
    /// - Parameter product: The Product to purchase
    /// - Returns: PurchaseResult indicating success, cancellation, or pending approval
    func purchase(_ product: Product) async throws -> PurchaseResult {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                // Verify the transaction
                if case .verified(let transaction) = verification {
                    // Finish the transaction
                    await transaction.finish()
                    
                    // Update entitlement state
                    isPro = true
                    
                    return .success
                } else {
                    // Verification failed
                    throw PaywallError.verificationFailed
                }
                
            case .userCancelled:
                // User cancelled the purchase
                return .userCancelled
                
            case .pending:
                // Purchase is pending (e.g., parental approval)
                return .pending
                
            @unknown default:
                throw PaywallError.unknownResult
            }
        } catch {
            // Don't wrap already-wrapped errors
            if error is PaywallError {
                throw error
            }
            throw PaywallError.purchaseFailed(error)
        }
    }
    
    // MARK: - Restore Purchases
    
    /// Restores previous purchases by syncing with App Store
    /// Useful for users who reinstalled the app or switched devices
    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Sync with App Store
            try await AppStore.sync()
            
            // Re-check entitlements
            await checkEntitlements()
        } catch {
            throw PaywallError.restoreFailed(error)
        }
    }
    
    // MARK: - Debug Bypass
    
    #if DEBUG
    /// Debug-only method to bypass paywall without purchasing
    /// Useful for testing Pro features during development
    func bypassPaywall() {
        isPro = true
        UserDefaults.standard.set(true, forKey: "debugProUnlocked")
    }
    
    /// Check if debug bypass is active
    var isDebugBypassed: Bool {
        UserDefaults.standard.bool(forKey: "debugProUnlocked")
    }
    #endif
}

// MARK: - Error Types

enum PaywallError: LocalizedError {
    case productLoadFailed(Error)
    case purchaseFailed(Error)
    case verificationFailed
    case restoreFailed(Error)
    case unknownResult
    
    var errorDescription: String? {
        switch self {
        case .productLoadFailed(let error):
            return "Failed to load products: \(error.localizedDescription)"
        case .purchaseFailed(let error):
            return "Purchase failed: \(error.localizedDescription)"
        case .verificationFailed:
            return "Could not verify purchase"
        case .restoreFailed(let error):
            return "Failed to restore purchases: \(error.localizedDescription)"
        case .unknownResult:
            return "Unknown purchase result"
        }
    }
}
