import SwiftUI
import SwiftData

@main
struct MoveProofApp: App {
    @State private var paywallService = PaywallService()
    @State private var scanCountService = ScanCountService.shared
    @State private var reviewService = ReviewService.shared
    @State private var iCloudSyncService = iCloudSyncService.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(paywallService)
                .environment(scanCountService)
                .environment(reviewService)
                .environment(iCloudSyncService)
        }
        .modelContainer(sharedModelContainer)
    }
    
    // MARK: - Shared Model Container
    
    /// Shared SwiftData model container with CloudKit sync configuration
    /// CloudKit sync is enabled when user is Pro and has iCloud sync enabled
    var sharedModelContainer: ModelContainer {
        // Configure CloudKit sync based on Pro status and iCloud sync setting
        let shouldEnableCloudKit = iCloudSyncService.isSyncEnabled && paywallService.isPro
        
        let schema = Schema([
            Lease.self,
            LeaseScan.self
        ])
        
        let modelConfiguration: ModelConfiguration
        
        if shouldEnableCloudKit {
            // Enable CloudKit sync with automatic database
            modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .automatic
            )
        } else {
            // Use local storage only (no CloudKit sync)
            modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .none
            )
        }
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
