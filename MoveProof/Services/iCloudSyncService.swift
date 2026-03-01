//
//  iCloudSyncService.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 7.5: iCloud Sync Toggle (Pro Feature)
//

import Foundation
import SwiftUI
import SwiftData
import CloudKit

/// Service to manage iCloud sync state and CloudKit container configuration
@Observable
@MainActor
final class iCloudSyncService {
    // MARK: - Singleton
    
    static let shared = iCloudSyncService()
    
    // MARK: - Published State
    
    /// Whether iCloud sync is enabled (bound to UserDefaults)
    var isSyncEnabled: Bool {
        get {
            UserDefaults.standard.bool(forKey: UserDefaultsKey.iCloudSyncEnabled)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: UserDefaultsKey.iCloudSyncEnabled)
        }
    }
    
    /// iCloud account status
    var accountStatus: CKAccountStatus = .couldNotDetermine
    
    /// Whether user is signed into iCloud
    var isSignedIntoiCloud: Bool {
        accountStatus == .available
    }
    
    /// Last sync timestamp (for UI display)
    var lastSyncDate: Date?
    
    /// Sync error message (if any)
    var syncErrorMessage: String?
    
    // MARK: - Initialization
    
    private init() {
        Task {
            await checkiCloudAccountStatus()
        }
    }
    
    // MARK: - iCloud Account Status
    
    /// Check iCloud account status
    func checkiCloudAccountStatus() async {
        do {
            let container = CKContainer(identifier: "iCloud.com.kellyclaudeai.moveproof")
            accountStatus = try await container.accountStatus()
            
            if !isSignedIntoiCloud {
                // User not signed into iCloud - disable sync
                isSyncEnabled = false
            }
        } catch {
            print("❌ Failed to check iCloud account status: \(error.localizedDescription)")
            accountStatus = .couldNotDetermine
        }
    }
    
    // MARK: - Sync Control
    
    /// Enable iCloud sync
    /// This requires SwiftData model container to be recreated with CloudKit configuration
    func enableSync() async throws {
        // Check iCloud account status first
        await checkiCloudAccountStatus()
        
        guard isSignedIntoiCloud else {
            throw iCloudSyncError.notSignedIn
        }
        
        // Update UserDefaults flag
        isSyncEnabled = true
        
        // Log sync enabled
        print("✓ iCloud sync enabled")
        
        // Note: SwiftData CloudKit sync is configured in MoveProofApp.swift
        // The app needs to observe this flag and recreate the model container
        // with CloudKit configuration when enabled
    }
    
    /// Disable iCloud sync
    /// Keeps local data but stops syncing to CloudKit
    func disableSync() {
        isSyncEnabled = false
        
        // Log sync disabled
        print("✓ iCloud sync disabled (local data retained)")
        
        // Note: App should recreate model container without CloudKit when disabled
    }
    
    /// Manual sync trigger (for retry after error)
    func triggerManualSync() async {
        guard isSyncEnabled else { return }
        guard isSignedIntoiCloud else { return }
        
        // CloudKit sync is automatic with SwiftData
        // This method is a placeholder for future manual sync trigger if needed
        lastSyncDate = Date()
    }
}

// MARK: - Error Types

enum iCloudSyncError: LocalizedError {
    case notSignedIn
    case syncFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .notSignedIn:
            return "iCloud Required\n\nSign in to iCloud in Settings to sync your leases across devices."
        case .syncFailed(let error):
            return "Sync failed: \(error.localizedDescription)"
        }
    }
}
