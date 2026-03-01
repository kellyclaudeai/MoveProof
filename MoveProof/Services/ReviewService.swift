//
//  ReviewService.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 8.4: Rate MoveProof (SKStoreReviewController)
//

import SwiftUI
import StoreKit

/// ReviewService manages App Store review request tracking to prevent spam
/// 
/// Limits review prompts to 3 times per year following Apple's best practices.
/// Tracks request count and last request date in UserDefaults.
@Observable
@MainActor
final class ReviewService {
    // MARK: - Constants
    
    /// Maximum number of review requests allowed per year (aligns with Apple's limit)
    private static let maxRequestsPerYear = 3
    
    /// Number of seconds in a year (365 days)
    private static let secondsInYear: TimeInterval = 365 * 24 * 60 * 60
    
    // MARK: - Published State
    
    /// Current number of review requests made this year
    /// Backed by UserDefaults for persistence across app launches
    var reviewRequestCount: Int {
        didSet {
            UserDefaults.standard.set(reviewRequestCount, forKey: UserDefaultsKey.reviewRequestCount)
        }
    }
    
    /// Timestamp of the last review request
    /// Stored as TimeInterval (seconds since 1970)
    var lastReviewRequestDate: Date? {
        didSet {
            if let date = lastReviewRequestDate {
                UserDefaults.standard.set(date.timeIntervalSince1970, forKey: UserDefaultsKey.lastReviewRequestDate)
            } else {
                UserDefaults.standard.removeObject(forKey: UserDefaultsKey.lastReviewRequestDate)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    /// Whether the user can be prompted for a review
    /// Returns false if limit reached or too soon since last request
    var canRequestReview: Bool {
        // Check if we've exceeded the yearly limit
        guard reviewRequestCount < Self.maxRequestsPerYear else {
            return false
        }
        
        // Check if enough time has passed since last request
        if let lastRequest = lastReviewRequestDate {
            let yearAgo = Date().addingTimeInterval(-Self.secondsInYear)
            
            // If last request was within the past year, check count
            if lastRequest > yearAgo {
                // Already at limit for this year
                return reviewRequestCount < Self.maxRequestsPerYear
            } else {
                // Last request was over a year ago, reset counter
                // This will be done when requestReview() is called
                return true
            }
        }
        
        // No previous request, can proceed
        return true
    }
    
    /// Number of review requests remaining this year
    var requestsRemaining: Int {
        guard let lastRequest = lastReviewRequestDate else {
            return Self.maxRequestsPerYear
        }
        
        let yearAgo = Date().addingTimeInterval(-Self.secondsInYear)
        
        // If last request was over a year ago, reset count
        if lastRequest <= yearAgo {
            return Self.maxRequestsPerYear
        }
        
        return max(0, Self.maxRequestsPerYear - reviewRequestCount)
    }
    
    // MARK: - Initialization
    
    init() {
        // Load persisted review request count
        self.reviewRequestCount = UserDefaults.standard.integer(forKey: UserDefaultsKey.reviewRequestCount)
        
        // Load persisted last request date
        let timestamp = UserDefaults.standard.double(forKey: UserDefaultsKey.lastReviewRequestDate)
        if timestamp > 0 {
            self.lastReviewRequestDate = Date(timeIntervalSince1970: timestamp)
        } else {
            self.lastReviewRequestDate = nil
        }
        
        // Reset counter if last request was over a year ago
        resetCountIfNeeded()
    }
    
    // MARK: - Public Methods
    
    /// Requests an App Store review if within limits
    /// 
    /// This method checks whether a review can be requested based on:
    /// - Number of requests this year (max 3)
    /// - Time since last request (resets after 1 year)
    /// 
    /// If the limit is reached, provides a fallback to direct App Store link.
    /// 
    /// - Parameter windowScene: The window scene to present the review prompt in
    /// - Returns: True if review prompt was shown, false if limit reached
    @discardableResult
    func requestReview(in windowScene: UIWindowScene?) -> Bool {
        // Reset counter if needed (over a year since last request)
        resetCountIfNeeded()
        
        // Check if we can request a review
        guard canRequestReview else {
            print("⚠️ Review request limit reached (\(reviewRequestCount)/\(Self.maxRequestsPerYear) this year)")
            return false
        }
        
        // Request the review via SKStoreReviewController
        if let scene = windowScene {
            SKStoreReviewController.requestReview(in: scene)
            
            // Update tracking
            reviewRequestCount += 1
            lastReviewRequestDate = Date()
            
            print("✓ Review request shown (count: \(reviewRequestCount)/\(Self.maxRequestsPerYear))")
            return true
        } else {
            print("⚠️ No window scene available for review request")
            return false
        }
    }
    
    /// Opens the App Store review page directly
    /// 
    /// Use as fallback when SKStoreReviewController limit is reached.
    /// This does NOT count against the tracking limit since it's a manual action.
    /// 
    /// - Parameter appID: The App Store app ID (placeholder for now)
    func openAppStoreReviewPage(appID: String = "APP_ID") {
        let urlString = "https://apps.apple.com/app/id\(appID)?action=write-review"
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
            print("✓ Opened App Store review page")
        }
    }
    
    /// Resets the review request counter to 0
    /// 
    /// Used for:
    /// - Automatic reset when over a year has passed
    /// - Debug testing (Story 8.4)
    /// 
    /// - Note: Does NOT reset the last request date, only the counter
    func resetCounter() {
        reviewRequestCount = 0
        print("✓ Review request counter reset")
    }
    
    // MARK: - Private Methods
    
    /// Resets the counter if the last request was over a year ago
    private func resetCountIfNeeded() {
        guard let lastRequest = lastReviewRequestDate else {
            return
        }
        
        let yearAgo = Date().addingTimeInterval(-Self.secondsInYear)
        
        if lastRequest <= yearAgo {
            // Over a year has passed, reset the counter
            reviewRequestCount = 0
            print("✓ Review counter auto-reset (last request: \(lastRequest))")
        }
    }
    
    // MARK: - Singleton
    
    /// Shared instance for global access
    /// Injected via environment in MoveProofApp.swift
    static let shared = ReviewService()
}
