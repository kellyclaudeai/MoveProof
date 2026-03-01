//
//  OnboardingView.swift
//  MoveProof
//
//  Story 2.4: Onboarding Flow Coordination & State Management
//  Created: 2026-02-28
//

import SwiftUI

/// Parent container view for onboarding flow with TabView navigation
struct OnboardingView: View {
    @State private var viewModel = OnboardingViewModel()
    @Environment(PaywallService.self) private var paywallService
    
    var body: some View {
        TabView(selection: $viewModel.currentPage) {
            // Page 0: Welcome Screen
            WelcomeView(onGetStarted: {
                viewModel.advancePage()
            })
            .tag(0)
            
            // Page 1: How It Works Screen
            HowItWorksView(
                onContinue: {
                    viewModel.advancePage()
                },
                onSkip: {
                    viewModel.skipOnboarding()
                }
            )
            .tag(1)
            
            // Page 2: Pricing Screen
            PricingView(
                onStartFree: {
                    viewModel.advancePage()
                },
                onGoPro: {
                    // Open paywall, then advance to permission screen
                    // For now, just advance (paywall integration in Story 7.1)
                    viewModel.advancePage()
                }
            )
            .tag(2)
            
            // Page 3: Permission Screen
            PermissionView(onComplete: {
                viewModel.completeOnboarding()
            })
            .tag(3)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

// MARK: - Preview

#Preview {
    OnboardingView()
        .environment(PaywallService())
}
