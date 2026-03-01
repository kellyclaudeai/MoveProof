import Foundation
import SwiftData

@Model
final class Lease {
    var id: UUID
    var address: String              // User-entered name (e.g., "123 Main St Apt 4B")
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade)
    var scans: [LeaseScan] = []      // One-to-many relationship
    
    init(address: String) {
        self.id = UUID()
        self.address = address
        self.createdAt = Date()
    }
}

// MARK: - Preview Helpers

extension Lease {
    /// Sample lease with multiple scanned pages
    static let sampleWithScans: Lease = {
        let lease = Lease(address: "123 Main St Apt 4B")
        // Note: In previews, we can't easily add scans due to SwiftData relationships
        // Use mock data in views instead
        return lease
    }()
    
    /// Sample lease without any scans yet
    static let sampleEmpty = Lease(address: "456 Oak Ave Unit 2C")
    
    /// Sample lease with long address
    static let sampleLongAddress = Lease(address: "789 Westminster Boulevard Penthouse Suite 1234, Downtown District")
    
    /// Array of sample leases for list previews
    static let samples: [Lease] = [
        Lease(address: "123 Main St Apt 4B"),
        Lease(address: "456 Oak Ave Unit 2C"),
        Lease(address: "789 Pine Rd"),
        Lease(address: "101 Elm Street Apartment 5A"),
        Lease(address: "202 Maple Dr Condo #12")
    ]
}
