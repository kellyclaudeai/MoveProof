import Foundation

enum Config {
    /// Edge function URL for AI lease analysis
    /// TODO: Replace with production URL before deployment
    static let aiProxyURL = "https://your-worker.your-name.workers.dev/api/analyze"
    
    #if DEBUG
    static let isDebugBuild = true
    #else
    static let isDebugBuild = false
    #endif
}
