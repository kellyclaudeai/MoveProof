import SwiftUI

/// ScanCountService manages free tier scan count tracking and limit enforcement
/// 
/// Free tier users are limited to 5 total scans. This service persists the count
/// in UserDefaults and provides computed properties for remaining scans and limit checking.
@Observable
@MainActor
final class ScanCountService {
    // MARK: - Constants
    
    /// Maximum number of scans allowed in free tier
    private static let freeTierLimit = 5
    
    // MARK: - Published State
    
    /// Current number of scans completed by the user
    /// Backed by UserDefaults for persistence across app launches
    var scanCount: Int {
        didSet {
            UserDefaults.standard.set(scanCount, forKey: UserDefaultsKey.scanCount)
        }
    }
    
    // MARK: - Computed Properties
    
    /// Number of scans remaining before hitting free tier limit
    /// Returns 0 if limit already reached
    var scansRemaining: Int {
        max(0, Self.freeTierLimit - scanCount)
    }
    
    /// Whether the user has reached the free tier scan limit
    /// Used to gate camera access and show paywall
    var hasReachedLimit: Bool {
        scanCount >= Self.freeTierLimit
    }
    
    // MARK: - Initialization
    
    init() {
        // Load persisted scan count from UserDefaults
        self.scanCount = UserDefaults.standard.integer(forKey: UserDefaultsKey.scanCount)
    }
    
    // MARK: - Public Methods
    
    /// Increments the scan count by 1
    /// 
    /// Should be called after successful OCR extraction to track usage.
    /// Do NOT call on retakes, analysis failures, or duplicate scans.
    /// 
    /// - Note: This method is called from:
    ///   - Camera capture flow (Story 3.6) after OCR completes
    ///   - Photo import flow (Story 3.2) after OCR completes
    func incrementScanCount() {
        scanCount += 1
    }
    
    /// Resets the scan count to 0
    /// 
    /// Used for:
    /// - Debug testing (Story 6.3)
    /// - Pro unlock (Story 7.8) - Pro users bypass limit check
    /// 
    /// - Note: This does NOT unlock Pro features, it only resets the counter.
    ///   For Pro users, the `hasReachedLimit` check should bypass this service entirely.
    func resetScanCount() {
        scanCount = 0
    }
    
    // MARK: - Singleton
    
    /// Shared instance for global access
    /// Injected via environment in MoveProofApp.swift
    static let shared = ScanCountService()
}
