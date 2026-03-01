//
//  PermissionView.swift
//  MoveProof
//
//  Story 2.3: Onboarding Camera Permission Screen
//  Created: 2026-02-28
//

import SwiftUI
import AVFoundation

struct PermissionView: View {
    @State private var permissionStatus: PermissionStatus = .notDetermined
    @State private var showingError: Bool = false
    var onComplete: () -> Void
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer()
                
                // Icon
                cameraIcon
                
                // Headline
                headline
                
                // Explanation
                explanation
                
                // Privacy note
                privacyNote
                
                Spacer()
                
                // Bottom action button
                bottomActions
            }
            .padding(.horizontal, 24)
        }
        .background(Color.white)
        .onAppear {
            checkPermissionStatus()
        }
    }
    
    // MARK: - Camera Icon
    
    private var cameraIcon: some View {
        ZStack {
            Circle()
                .fill(Color(red: 243/255, green: 244/255, blue: 246/255)) // Gray 100
                .frame(width: 120, height: 120)
            
            Image(systemName: "camera.fill")
                .font(.system(size: 80))
                .foregroundColor(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600
        }
        .padding(.bottom, 32)
    }
    
    // MARK: - Headline
    
    private var headline: some View {
        Text("MoveProof Needs Camera Access")
            .font(.title)
            .fontWeight(.bold)
            .foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255)) // Gray 900
            .multilineTextAlignment(.center)
            .padding(.bottom, 16)
    }
    
    // MARK: - Explanation
    
    private var explanation: some View {
        Text("To scan your lease pages, we need permission to use your camera. Your photos are never uploaded — OCR happens on-device.")
            .font(.body)
            .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255)) // Gray 500
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 24)
    }
    
    // MARK: - Privacy Note
    
    private var privacyNote: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255)) // Gray 500
            
            Text("100% private — all processing on your device")
                .font(.callout)
                .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255)) // Gray 500
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(red: 249/255, green: 250/255, blue: 251/255)) // Gray 50
        .cornerRadius(8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Privacy note: 100% private, all processing on your device")
    }
    
    // MARK: - Bottom Actions
    
    private var bottomActions: some View {
        VStack(spacing: 16) {
            // Primary button
            Button(action: handlePermissionAction) {
                Text(buttonText)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(buttonColor)
                    .cornerRadius(12)
            }
            .accessibilityLabel(buttonAccessibilityLabel)
            .accessibilityHint(buttonAccessibilityHint)
            
            // Error message (if permission denied)
            if showingError {
                errorMessage
            }
            
            // Page indicator (4 dots, fourth selected)
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(Color(red: 209/255, green: 213/255, blue: 219/255)) // Gray 300
                        .frame(width: 8, height: 8)
                }
                
                Circle()
                    .fill(Color(red: 37/255, green: 99/255, blue: 235/255)) // Blue 600 (selected - page 4)
                    .frame(width: 8, height: 8)
            }
            .padding(.bottom, 24)
        }
    }
    
    // MARK: - Error Message
    
    private var errorMessage: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 16))
                .foregroundColor(Color(red: 220/255, green: 38/255, blue: 38/255)) // Red 600
            
            Text("Camera access is required to scan leases. Please enable in Settings.")
                .font(.callout)
                .foregroundColor(Color(red: 153/255, green: 27/255, blue: 27/255)) // Red 700
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(red: 254/255, green: 242/255, blue: 242/255)) // Red 50
        .cornerRadius(8)
        .transition(.opacity)
    }
    
    // MARK: - Computed Properties
    
    private var buttonText: String {
        switch permissionStatus {
        case .notDetermined:
            return "Allow Camera Access"
        case .denied, .restricted:
            return "Open Settings"
        case .authorized:
            return "Continue"
        }
    }
    
    private var buttonColor: Color {
        switch permissionStatus {
        case .denied, .restricted:
            return Color(red: 107/255, green: 114/255, blue: 128/255) // Gray 500
        default:
            return Color(red: 37/255, green: 99/255, blue: 235/255) // Blue 600
        }
    }
    
    private var buttonAccessibilityLabel: String {
        switch permissionStatus {
        case .notDetermined:
            return "Allow camera access button"
        case .denied, .restricted:
            return "Open Settings button"
        case .authorized:
            return "Continue button"
        }
    }
    
    private var buttonAccessibilityHint: String {
        switch permissionStatus {
        case .notDetermined:
            return "Requests camera permission to scan lease pages"
        case .denied, .restricted:
            return "Opens iOS Settings to enable camera permission"
        case .authorized:
            return "Completes onboarding and continues to home screen"
        }
    }
    
    // MARK: - Permission Handling
    
    private func checkPermissionStatus() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        permissionStatus = PermissionStatus(from: status)
    }
    
    private func handlePermissionAction() {
        switch permissionStatus {
        case .notDetermined:
            requestCameraPermission()
        case .denied, .restricted:
            openSettings()
        case .authorized:
            completeOnboarding()
        }
    }
    
    private func requestCameraPermission() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted {
                    permissionStatus = .authorized
                    // Brief delay before completing to show success state
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        completeOnboarding()
                    }
                } else {
                    permissionStatus = .denied
                    showingError = true
                }
            }
        }
    }
    
    private func openSettings() {
        if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsUrl)
        }
    }
    
    private func completeOnboarding() {
        onComplete()
    }
}

// MARK: - Permission Status

private enum PermissionStatus {
    case notDetermined
    case denied
    case restricted
    case authorized
    
    init(from avStatus: AVAuthorizationStatus) {
        switch avStatus {
        case .notDetermined:
            self = .notDetermined
        case .restricted:
            self = .restricted
        case .denied:
            self = .denied
        case .authorized:
            self = .authorized
        @unknown default:
            self = .notDetermined
        }
    }
}

// MARK: - Preview

#Preview {
    PermissionView(onComplete: {
        print("Permission granted, completing onboarding")
    })
}
