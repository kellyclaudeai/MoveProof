import Foundation

/// Centralized UserDefaults keys for type-safe access
enum UserDefaultsKey {
    /// Number of scans completed by the user (free tier: max 5)
    static let scanCount = "scanCount"
    
    /// Whether the user has completed onboarding
    static let hasSeenOnboarding = "hasSeenOnboarding"
    
    /// Number of times user has been prompted for App Store review
    static let reviewRequestCount = "reviewRequestCount"
    
    /// Timestamp of the last review request (stored as TimeInterval)
    static let lastReviewRequestDate = "lastReviewRequestDate"
    
    /// User's preferred sort option for lease list (date or address)
    static let leaseSortOption = "leaseSortOption"
    
    /// Whether iCloud sync is enabled (Pro feature)
    static let iCloudSyncEnabled = "iCloudSyncEnabled"
    
    #if DEBUG
    /// Debug-only flag for Pro unlock without purchase
    static let debugProUnlocked = "debugProUnlocked"
    #endif
}
