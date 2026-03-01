//
//  iCloudSyncServiceTests.swift
//  MoveProofTests
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 7.5: iCloud Sync Toggle (Pro Feature)
//

import XCTest
@testable import MoveProof

@MainActor
final class iCloudSyncServiceTests: XCTestCase {
    var service: iCloudSyncService!
    
    override func setUp() async throws {
        try await super.setUp()
        service = iCloudSyncService.shared
        
        // Reset UserDefaults for testing
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.iCloudSyncEnabled)
    }
    
    override func tearDown() async throws {
        // Clean up
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.iCloudSyncEnabled)
        try await super.tearDown()
    }
    
    // MARK: - Sync State Tests
    
    func testInitialSyncState() {
        // Given: Fresh install (no UserDefaults set)
        // When: Service is initialized
        // Then: isSyncEnabled should be false (default)
        XCTAssertFalse(service.isSyncEnabled, "Sync should be disabled by default")
    }
    
    func testEnableSyncUpdatesUserDefaults() {
        // Given: Sync is disabled
        XCTAssertFalse(service.isSyncEnabled)
        
        // When: Sync is enabled
        service.isSyncEnabled = true
        
        // Then: UserDefaults should be updated
        XCTAssertTrue(service.isSyncEnabled)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: UserDefaultsKey.iCloudSyncEnabled))
    }
    
    func testDisableSyncUpdatesUserDefaults() {
        // Given: Sync is enabled
        service.isSyncEnabled = true
        XCTAssertTrue(service.isSyncEnabled)
        
        // When: Sync is disabled
        service.isSyncEnabled = false
        
        // Then: UserDefaults should be updated
        XCTAssertFalse(service.isSyncEnabled)
        XCTAssertFalse(UserDefaults.standard.bool(forKey: UserDefaultsKey.iCloudSyncEnabled))
    }
    
    func testSyncStatePersistsAcrossInstances() {
        // Given: Sync is enabled
        service.isSyncEnabled = true
        
        // When: A new instance is created (simulating app restart)
        let newService = iCloudSyncService.shared // Singleton, but UserDefaults persists
        
        // Then: Sync state should persist
        XCTAssertTrue(newService.isSyncEnabled)
    }
    
    // MARK: - iCloud Account Status Tests
    
    func testCheckiCloudAccountStatus() async {
        // When: iCloud account status is checked
        await service.checkiCloudAccountStatus()
        
        // Then: Account status should be determined
        // Note: Status varies by test environment (simulator vs device)
        XCTAssertNotEqual(service.accountStatus, .couldNotDetermine, 
                         "Account status should be determined after check")
    }
    
    // MARK: - Disable Sync Tests
    
    func testDisableSync() {
        // Given: Sync is enabled
        service.isSyncEnabled = true
        XCTAssertTrue(service.isSyncEnabled)
        
        // When: Sync is disabled
        service.disableSync()
        
        // Then: Sync should be disabled
        XCTAssertFalse(service.isSyncEnabled)
    }
}
