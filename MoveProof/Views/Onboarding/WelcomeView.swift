//
//  WelcomeView.swift
//  MoveProof
//
//  Story 2.1: Onboarding Welcome Screen
//  Created: 2026-02-28
//

import SwiftUI

struct WelcomeView: View {
    var onGetStarted: () -> Void
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Hero Section (Top 40%)
                heroSection(height: geometry.size.height * 0.4)
                
                // Content Section (Bottom 60%)
                contentSection(height: geometry.size.height * 0.6)
            }
            .ignoresSafeArea(edges: .top)
        }
    }
    
    // MARK: - Hero Section
    
    private func heroSection(height: CGFloat) -> some View {
        ZStack {
            // Gradient background (Blue 600 → Blue 700)
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 37/255, green: 99/255, blue: 235/255), // Blue 600
                    Color(red: 29/255, green: 78/255, blue: 216/255)  // Blue 700
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            
            // App icon placeholder
            Image(systemName: "doc.text.viewfinder")
                .font(.system(size: 120, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Content Section
    
    private func contentSection(height: CGFloat) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 16) {
                // Headline
                Text("Understand Your Lease Before You Sign")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255)) // Gray 900
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
                    .fixedSize(horizontal: false, vertical: true)
                
                // Subheadline
                Text("AI-powered clause analysis in seconds")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255)) // Gray 500
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 32)
            .padding(.horizontal, 24)
            
            Spacer()
            
            // CTA Button
            VStack(spacing: 16) {
                Button(action: onGetStarted) {
                    Text("Get Started")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600
                        .cornerRadius(12)
                }
                .padding(.horizontal, 24)
                
                // Page indicator (4 dots, first selected)
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600 (selected)
                        .frame(width: 8, height: 8)
                    
                    ForEach(0..<3, id: \.self) { _ in
                        Circle()
                            .fill(Color(red: 209/255, green: 213/255, blue: 219/255)) // Gray 300
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedCornersShape(corners: [.topLeft, .topRight], radius: 24))
    }
}

// MARK: - Custom Shape for Rounded Top Corners

struct RoundedCornersShape: Shape {
    var corners: UIRectCorner
    var radius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview

#Preview {
    WelcomeView(onGetStarted: {
        print("Get Started tapped")
    })
}
