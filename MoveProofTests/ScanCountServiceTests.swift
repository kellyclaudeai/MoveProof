import Testing
import Foundation
@testable import MoveProof

/// Unit tests for ScanCountService free tier tracking
@Suite struct ScanCountServiceTests {
    
    // MARK: - Initialization Tests
    
    @Test("ScanCountService initializes with scanCount from UserDefaults")
    @MainActor
    func testInitialization() {
        // Clean slate
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
        
        let service = ScanCountService()
        
        // Should initialize with 0 scans
        #expect(service.scanCount == 0)
        #expect(service.scansRemaining == 5)
        #expect(service.hasReachedLimit == false)
    }
    
    @Test("ScanCountService loads persisted scan count")
    @MainActor
    func testPersistenceLoad() {
        // Set a persisted scan count
        UserDefaults.standard.set(3, forKey: UserDefaultsKey.scanCount)
        
        let service = ScanCountService()
        
        // Should load persisted value
        #expect(service.scanCount == 3)
        #expect(service.scansRemaining == 2)
        #expect(service.hasReachedLimit == false)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
    
    // MARK: - Increment Tests
    
    @Test("incrementScanCount() increases count by 1")
    @MainActor
    func testIncrementScanCount() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
        
        let service = ScanCountService()
        
        // Initial state
        #expect(service.scanCount == 0)
        
        // Increment
        service.incrementScanCount()
        
        // Should increase to 1
        #expect(service.scanCount == 1)
        #expect(service.scansRemaining == 4)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
    
    @Test("incrementScanCount() persists to UserDefaults")
    @MainActor
    func testIncrementPersistence() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
        
        let service = ScanCountService()
        
        // Increment multiple times
        service.incrementScanCount()
        service.incrementScanCount()
        service.incrementScanCount()
        
        // Verify UserDefaults was updated
        let persistedValue = UserDefaults.standard.integer(forKey: UserDefaultsKey.scanCount)
        #expect(persistedValue == 3)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
    
    // MARK: - Computed Properties Tests
    
    @Test("scansRemaining computes correctly")
    @MainActor
    func testScansRemaining() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
        
        let service = ScanCountService()
        
        // 0 scans → 5 remaining
        #expect(service.scansRemaining == 5)
        
        // 2 scans → 3 remaining
        service.incrementScanCount()
        service.incrementScanCount()
        #expect(service.scansRemaining == 3)
        
        // 5 scans → 0 remaining
        service.incrementScanCount()
        service.incrementScanCount()
        service.incrementScanCount()
        #expect(service.scansRemaining == 0)
        
        // 6 scans → 0 remaining (never negative)
        service.incrementScanCount()
        #expect(service.scansRemaining == 0)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
    
    @Test("hasReachedLimit flags true at 5 scans")
    @MainActor
    func testHasReachedLimit() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
        
        let service = ScanCountService()
        
        // Should be false initially
        #expect(service.hasReachedLimit == false)
        
        // Increment to 4 scans
        for _ in 0..<4 {
            service.incrementScanCount()
        }
        #expect(service.hasReachedLimit == false)
        
        // 5th scan hits limit
        service.incrementScanCount()
        #expect(service.hasReachedLimit == true)
        #expect(service.scanCount == 5)
        
        // 6th scan still at limit
        service.incrementScanCount()
        #expect(service.hasReachedLimit == true)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
    
    // MARK: - Reset Tests
    
    @Test("resetScanCount() clears count to 0")
    @MainActor
    func testResetScanCount() {
        UserDefaults.standard.set(5, forKey: UserDefaultsKey.scanCount)
        
        let service = ScanCountService()
        
        // Should load as 5
        #expect(service.scanCount == 5)
        #expect(service.hasReachedLimit == true)
        
        // Reset
        service.resetScanCount()
        
        // Should be back to 0
        #expect(service.scanCount == 0)
        #expect(service.scansRemaining == 5)
        #expect(service.hasReachedLimit == false)
        
        // Verify persisted
        let persistedValue = UserDefaults.standard.integer(forKey: UserDefaultsKey.scanCount)
        #expect(persistedValue == 0)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
    
    // MARK: - Edge Cases
    
    @Test("Multiple service instances share UserDefaults state")
    @MainActor
    func testSharedState() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
        
        let service1 = ScanCountService()
        service1.incrementScanCount()
        service1.incrementScanCount()
        
        // Create second instance
        let service2 = ScanCountService()
        
        // Should load the same count from UserDefaults
        #expect(service2.scanCount == 2)
        
        // Increment on second instance
        service2.incrementScanCount()
        
        // Verify persistence
        let persistedValue = UserDefaults.standard.integer(forKey: UserDefaultsKey.scanCount)
        #expect(persistedValue == 3)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
    
    @Test("Singleton shared instance is accessible")
    @MainActor
    func testSharedInstance() {
        // Verify singleton exists
        let shared = ScanCountService.shared
        
        #expect(shared.scanCount >= 0)
        #expect(shared.scansRemaining >= 0)
    }
}

// MARK: - Test Helpers

extension ScanCountServiceTests {
    /// Helper to clean up UserDefaults after test suite
    static func cleanup() {
        UserDefaults.standard.removeObject(forKey: UserDefaultsKey.scanCount)
    }
}

// MARK: - Integration Test Documentation

/*
 INTEGRATION TESTING NOTES:
 
 Story 6.1 Acceptance Criteria Coverage:
 
 ✅ Models/UserDefaultsKey.swift enum extended with scanCount key
 ✅ Services/ScanCountService.swift created with @Observable
 ✅ var scanCount: Int (bound to UserDefaults)
 ✅ var scansRemaining: Int computed property
 ✅ var hasReachedLimit: Bool computed property
 ✅ func incrementScanCount()
 ✅ func resetScanCount()
 
 Real-World Usage (to be implemented in other stories):
 
 - Story 3.4: Call incrementScanCount() after successful OCR extraction
 - Story 3.6: Camera capture + OCR complete → increment
 - Story 3.2: Photo import + OCR complete → increment
 - Story 6.2: Check hasReachedLimit before opening camera
 - Story 6.3: Debug button calls resetScanCount()
 - Story 7.8: Pro users bypass hasReachedLimit check
 
 UI Integration (Story 5.6):
 
 Home screen scan summary card should display:
 - "[scansRemaining] of 5" scans left
 - Example: "3 of 5" when scanCount = 2
 
 Example usage in views:
 
 @Environment(ScanCountService.self) var scanCountService
 
 var body: some View {
     VStack {
         Text("\(scanCountService.scansRemaining) of 5")
         
         Button("Scan") {
             if scanCountService.hasReachedLimit {
                 // Show paywall
             } else {
                 // Open camera
             }
         }
     }
 }
 */
