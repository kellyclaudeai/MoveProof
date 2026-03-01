//
//  OnboardingViewModel.swift
//  MoveProof
//
//  Story 2.4: Onboarding Flow Coordination & State Management
//  Created: 2026-02-28
//

import Foundation
import SwiftUI

/// Manages onboarding state, page navigation, and UserDefaults persistence
@Observable
final class OnboardingViewModel {
    /// Current page index (0-3 for 4 onboarding screens)
    var currentPage: Int = 0
    
    /// Whether the user has completed onboarding (persisted in UserDefaults)
    var hasSeenOnboarding: Bool {
        get {
            UserDefaults.standard.bool(forKey: UserDefaultsKey.hasSeenOnboarding)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: UserDefaultsKey.hasSeenOnboarding)
        }
    }
    
    /// Computed property: whether to show onboarding flow
    var showOnboarding: Bool {
        !hasSeenOnboarding
    }
    
    // MARK: - Navigation Methods
    
    /// Advances to the next page in the onboarding flow
    func advancePage() {
        guard currentPage < 3 else {
            completeOnboarding()
            return
        }
        currentPage += 1
    }
    
    /// Skips onboarding and marks it as seen
    func skipOnboarding() {
        hasSeenOnboarding = true
    }
    
    /// Completes onboarding and marks it as seen
    func completeOnboarding() {
        hasSeenOnboarding = true
    }
}
