//
//  SettingsView.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 8.1: Settings Screen UI
//

import SwiftUI
import StoreKit
import MessageUI
import SwiftData
import WebKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PaywallService.self) private var paywallService
    @Environment(ReviewService.self) private var reviewService
    @Environment(iCloudSyncService.self) private var iCloudSyncService
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingMailComposer = false
    @State private var showingMailNotSetUpAlert = false
    @State private var showingClearCacheAlert = false
    @State private var showingClearAllDataAlert = false
    @State private var showingReviewLimitAlert = false
    @State private var showingPaywall = false
    @State private var showingICloudRequiredAlert = false
    @State private var showingSyncEnabledToast = false
    @State private var showingSyncDisabledToast = false
    @State private var cacheSize: String = "0 MB"
    @State private var showingProUnlockedToast = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                List {
                // MARK: - Account Section
                Section {
                    accountSection
                }
                
                // MARK: - Subscription Section (Pro users only)
                if paywallService.isPro {
                    Section("Subscription") {
                        subscriptionSection
                    }
                }
                
                // MARK: - Storage Section
                Section("Storage") {
                    storageSection
                }
                
                // MARK: - About Section
                Section("About") {
                    aboutSection
                }
                
                // MARK: - Advanced Section (DEBUG only)
                #if DEBUG
                Section("Developer") {
                    advancedSection
                }
                #endif
                }
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.large)
                
                // iCloud Sync Enabled Toast
                if showingSyncEnabledToast {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("iCloud sync enabled")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
                    .padding(.top, 60)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // iCloud Sync Disabled Toast
                if showingSyncDisabledToast {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.blue)
                        Text("iCloud sync disabled")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
                    .padding(.top, 60)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // Pro unlocked toast (debug)
                #if DEBUG
                if showingProUnlockedToast {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Pro unlocked (debug mode)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
                    .padding(.top, 60)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                #endif
            }
            .animation(.easeInOut, value: showingSyncEnabledToast)
            .animation(.easeInOut, value: showingSyncDisabledToast)
            .animation(.easeInOut, value: showingProUnlockedToast)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .sheet(isPresented: $showingMailComposer) {
                MailComposeView()
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView(isBlocking: false)
            }
            .alert("Mail Not Set Up", isPresented: $showingMailNotSetUpAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please configure Mail app or email support@moveproof.com directly.")
            }
            .alert("Clear Cache", isPresented: $showingClearCacheAlert) {
                Button("Clear", role: .destructive) {
                    clearCache()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will free up \(cacheSize) of storage.")
            }
            .alert("Delete All Leases?", isPresented: $showingClearAllDataAlert) {
                Button("Delete All", role: .destructive) {
                    clearAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all scanned leases and data. This cannot be undone.")
            }
            .alert("Review Limit Reached", isPresented: $showingReviewLimitAlert) {
                Button("Open App Store") {
                    reviewService.openAppStoreReviewPage()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You've already been prompted to review MoveProof \(reviewService.reviewRequestCount) times this year. You can review directly in the App Store.")
            }
            .alert("iCloud Required", isPresented: $showingICloudRequiredAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Sign in to iCloud in Settings to sync your leases across devices.")
            }
            .onAppear {
                calculateCacheSize()
                // Check iCloud status on appear
                Task {
                    await iCloudSyncService.checkiCloudAccountStatus()
                }
            }
        }
    }
    
    // MARK: - Account Section
    private var accountSection: some View {
        Group {
            if paywallService.isPro {
                // Pro status card
                ZStack {
                    LinearGradient(
                        colors: [Color.blue, Color.blue.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    HStack(spacing: 12) {
                        Image(systemName: "star.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.white)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("MoveProof Pro")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                            
                            Text("Active")
                                .font(.callout)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        Text("PRO")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.2))
                            .clipShape(Capsule())
                    }
                    .padding(20)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("MoveProof Pro, active subscription")
            } else {
                // Free tier row
                HStack(spacing: 12) {
                    Image(systemName: "person.circle")
                        .font(.system(size: 28))
                        .foregroundStyle(.secondary)
                    
                    Text("Free Plan")
                        .font(.body)
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Button {
                        showingPaywall = true
                    } label: {
                        Text("Upgrade")
                            .font(.callout)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.blue)
                            .clipShape(Capsule())
                    }
                }
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Free plan, tap Upgrade")
            }
        }
    }
    
    // MARK: - Subscription Section
    private var subscriptionSection: some View {
        Group {
            Button {
                openSubscriptionManagement()
            } label: {
                HStack {
                    Label("Manage Subscription", systemImage: "creditcard")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Button {
                restorePurchases()
            } label: {
                Label("Restore Purchases", systemImage: "arrow.clockwise")
            }
        }
    }
    
    // MARK: - Storage Section
    private var storageSection: some View {
        Group {
            // iCloud Sync Toggle (Pro-only)
            VStack(alignment: .leading, spacing: 4) {
                Toggle(isOn: Binding(
                    get: { iCloudSyncService.isSyncEnabled },
                    set: { newValue in
                        handleICloudSyncToggle(newValue)
                    }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("iCloud Sync")
                        
                        // Subtitle based on state
                        if !paywallService.isPro {
                            Text("Requires Pro")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else if !iCloudSyncService.isSignedIntoiCloud {
                            Text("Sign in to iCloud in Settings to enable sync")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Sync leases across devices")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .disabled(!paywallService.isPro || !iCloudSyncService.isSignedIntoiCloud)
                .accessibilityLabel("iCloud sync, toggle, \(iCloudSyncService.isSyncEnabled ? "currently enabled" : "currently disabled"), syncs leases across devices")
            }
            
            Button {
                showingClearCacheAlert = true
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Clear Cache")
                        Text("Frees up \(cacheSize)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)
        }
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        Group {
            NavigationLink {
                WebView(url: URL(string: "https://moveproof.com/privacy")!)
            } label: {
                Label("Privacy Policy", systemImage: "hand.raised")
            }
            
            NavigationLink {
                WebView(url: URL(string: "https://moveproof.com/terms")!)
            } label: {
                Label("Terms of Service", systemImage: "doc.text")
            }
            
            Button {
                // Check if mail is configured before showing composer (Story 8.3)
                if MFMailComposeViewController.canSendMail() {
                    showingMailComposer = true
                } else {
                    showingMailNotSetUpAlert = true
                }
            } label: {
                HStack {
                    Label("Contact Support", systemImage: "envelope")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)
            
            Button {
                requestReview()
            } label: {
                Label("Rate MoveProof", systemImage: "star")
            }
            
            HStack {
                Text("Version")
                    .foregroundStyle(.primary)
                Spacer()
                Text(appVersion)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Advanced Section (DEBUG)
    #if DEBUG
    private var advancedSection: some View {
        Group {
            Button {
                unlockProDebug()
            } label: {
                Label("🔓 Unlock Pro (Debug)", systemImage: "lock.open")
            }
            .accessibilityLabel("Unlock Pro, developer tool")
            .accessibilityHint("Bypasses paywall to enable Pro features for testing without purchasing")
            
            Button {
                resetScanCount()
            } label: {
                Label("🔓 Reset Scan Count", systemImage: "arrow.counterclockwise.circle")
            }
            .accessibilityLabel("Reset scan count, developer tool")
            .accessibilityHint("Resets free tier scan count to zero for testing without unlocking Pro features")
            
            Button {
                resetOnboarding()
            } label: {
                Label("Reset Onboarding", systemImage: "arrow.counterclockwise")
            }
            .accessibilityLabel("Reset onboarding, developer tool")
            .accessibilityHint("Clears the onboarding completion flag to show onboarding flow on next app launch")
            
            Button {
                resetReviewCounter()
            } label: {
                HStack {
                    Label("Reset Review Counter", systemImage: "star.slash")
                    Spacer()
                    Text("\(reviewService.reviewRequestCount)/3")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Button(role: .destructive) {
                showingClearAllDataAlert = true
            } label: {
                Label("Clear All Data", systemImage: "trash")
            }
            .accessibilityLabel("Clear all data, requires confirmation")
            .accessibilityHint("Permanently deletes all saved leases and resets scan count to zero")
        }
    }
    #endif
    
    // MARK: - Helper Properties
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (Build \(build))"
    }
    
    // MARK: - Helper Methods
    private func openSubscriptionManagement() {
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            UIApplication.shared.open(url)
        }
    }
    
    private func restorePurchases() {
        Task {
            do {
                try await paywallService.restorePurchases()
                // TODO: Show success toast (Story 7.3)
            } catch {
                // TODO: Show error alert (Story 7.3)
            }
        }
    }
    
    private func requestReview() {
        // Get the window scene for the review prompt
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            print("⚠️ No window scene available for review request")
            return
        }
        
        // Use ReviewService to request review with tracking
        let success = reviewService.requestReview(in: windowScene)
        
        // If limit reached, show fallback alert
        if !success {
            showingReviewLimitAlert = true
        }
    }
    
    private func calculateCacheSize() {
        // TODO: Calculate actual cache size
        cacheSize = "0 MB"
    }
    
    private func clearCache() {
        // TODO: Implement cache clearing
        calculateCacheSize()
    }
    
    private func handleICloudSyncToggle(_ newValue: Bool) {
        Task {
            if newValue {
                // Enabling sync
                do {
                    try await iCloudSyncService.enableSync()
                    
                    // Haptic feedback (success)
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                    
                    // Show toast
                    showingSyncEnabledToast = true
                    
                    // Hide toast after 2 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showingSyncEnabledToast = false
                    }
                } catch {
                    // Show error alert
                    if error is iCloudSyncError {
                        showingICloudRequiredAlert = true
                    }
                    
                    // Haptic feedback (error)
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.error)
                }
            } else {
                // Disabling sync
                iCloudSyncService.disableSync()
                
                // Haptic feedback (success)
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
                
                // Show toast
                showingSyncDisabledToast = true
                
                // Hide toast after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    showingSyncDisabledToast = false
                }
            }
        }
    }
    
    #if DEBUG
    private func unlockProDebug() {
        // Use PaywallService's debug bypass method (sets isPro + UserDefaults)
        paywallService.bypassPaywall()
        
        // Haptic feedback (success)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Show toast notification
        showingProUnlockedToast = true
        
        // Hide toast after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showingProUnlockedToast = false
        }
        
        // Log success for debugging
        print("✓ Pro unlocked (debug mode)")
    }
    
    private func resetScanCount() {
        // Reset scan count to 0 via ScanCountService
        ScanCountService.shared.resetScanCount()
        
        // Haptic feedback (success)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Log success (toast placeholder)
        print("✓ Scan count reset to 0 (debug)")
        
        // TODO: Show toast "Scan count reset to 0" when toast service is available (Story 6.3)
    }
    
    private func resetOnboarding() {
        // Clear onboarding flag in UserDefaults
        UserDefaults.standard.set(false, forKey: "hasSeenOnboarding")
        
        // Haptic feedback (success)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Log success (toast placeholder)
        print("✓ Onboarding reset - will show on next app launch")
        
        // TODO: Show toast "Onboarding reset" when toast service is available (Story 8.5)
    }
    
    private func resetReviewCounter() {
        reviewService.resetCounter()
        print("✓ Review counter reset to 0 (debug)")
        // TODO: Show toast "Review counter reset" (Story 8.4)
    }
    
    private func clearAllData() {
        // Delete all Lease objects from SwiftData
        // Cascade delete rule automatically removes all LeaseScan objects
        do {
            try modelContext.delete(model: Lease.self)
            try modelContext.save()
            
            // Reset scan count to 0
            ScanCountService.shared.resetScanCount()
            
            // Haptic feedback (success)
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            // Log success (toast placeholder)
            print("✓ All data cleared - leases deleted, scan count reset")
            
            // TODO: Show toast "All data cleared" when toast service is available (Story 8.5)
        } catch {
            // Error handling - log failure
            print("❌ Failed to clear all data: \(error.localizedDescription)")
            
            // Haptic feedback (error)
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
    }
    #endif
}

// MARK: - WebView
struct WebView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> WebViewController {
        WebViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: WebViewController, context: Context) {
        // No updates needed
    }
}

class WebViewController: UIViewController {
    let url: URL
    private var webView: WKWebView!
    private var loadingIndicator: UIActivityIndicatorView!
    private var errorView: UIView!
    private var errorLabel: UILabel!
    private var retryButton: UIButton!
    
    init(url: URL) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupNavigation()
        loadWebContent()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Setup WKWebView
        let webConfiguration = WKWebViewConfiguration()
        webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        
        // Setup loading indicator
        loadingIndicator = UIActivityIndicatorView(style: .large)
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
        
        // Setup error view
        errorView = UIView()
        errorView.translatesAutoresizingMaskIntoConstraints = false
        errorView.isHidden = true
        view.addSubview(errorView)
        
        errorLabel = UILabel()
        errorLabel.text = "Unable to load page"
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.font = .preferredFont(forTextStyle: .body)
        errorLabel.textColor = .secondaryLabel
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorView.addSubview(errorLabel)
        
        retryButton = UIButton(type: .system)
        retryButton.setTitle("Retry", for: .normal)
        retryButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        retryButton.addTarget(self, action: #selector(retryLoading), for: .touchUpInside)
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        errorView.addSubview(retryButton)
        
        // Layout constraints
        NSLayoutConstraint.activate([
            // WebView
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Loading indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Error view
            errorView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Error label
            errorLabel.centerXAnchor.constraint(equalTo: errorView.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: errorView.centerYAnchor, constant: -30),
            errorLabel.leadingAnchor.constraint(equalTo: errorView.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(equalTo: errorView.trailingAnchor, constant: -20),
            
            // Retry button
            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 20),
            retryButton.centerXAnchor.constraint(equalTo: errorView.centerXAnchor)
        ])
    }
    
    private func setupNavigation() {
        // Set navigation title based on URL
        if url.absoluteString.contains("privacy") {
            title = "Privacy Policy"
            webView.accessibilityLabel = "Privacy Policy web view"
        } else if url.absoluteString.contains("terms") {
            title = "Terms of Service"
            webView.accessibilityLabel = "Terms of Service web view"
        } else {
            title = "Legal"
            webView.accessibilityLabel = "Legal document web view"
        }
        
        navigationItem.largeTitleDisplayMode = .never
    }
    
    private func loadWebContent() {
        let request = URLRequest(url: url)
        webView.load(request)
        loadingIndicator.startAnimating()
        errorView.isHidden = true
    }
    
    @objc private func retryLoading() {
        loadWebContent()
    }
    
    private func showError() {
        webView.isHidden = true
        errorView.isHidden = false
        loadingIndicator.stopAnimating()
    }
    
    private func hideError() {
        webView.isHidden = false
        errorView.isHidden = true
    }
}

// MARK: - WKNavigationDelegate
extension WebViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadingIndicator.stopAnimating()
        hideError()
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        loadingIndicator.stopAnimating()
        showError()
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        loadingIndicator.stopAnimating()
        showError()
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // Open external links in Safari
        if navigationAction.navigationType == .linkActivated {
            if let url = navigationAction.request.url {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }
        }
        
        decisionHandler(.allow)
    }
}

// MARK: - Mail Compose View
// Story 8.3: Contact Support (Mail Compose)
// Enhanced with device info, app version, and Pro status
struct MailComposeView: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss
    @Environment(PaywallService.self) private var paywallService
    
    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let composer = MFMailComposeViewController()
        composer.mailComposeDelegate = context.coordinator
        
        // Pre-filled email template
        composer.setToRecipients(["support@moveproof.com"])
        composer.setSubject("MoveProof Support Request")
        
        // Gather device and app information
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        let iosVersion = UIDevice.current.systemVersion
        let deviceModel = getDeviceModel()
        let proStatus = paywallService.isPro ? "Pro" : "Free"
        
        let body = """
        Describe your issue or question here:
        
        
        
        ---
        App Version: \(version) (Build \(build))
        iOS Version: iOS \(iosVersion)
        Device: \(deviceModel)
        Pro Status: \(proStatus)
        """
        
        composer.setMessageBody(body, isHTML: false)
        
        // VoiceOver accessibility
        composer.view.accessibilityLabel = "Contact Support, opens email compose with pre-filled template"
        
        return composer
    }
    
    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {
        // No updates needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(dismiss: dismiss)
    }
    
    // Get detailed device model name
    private func getDeviceModel() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        
        // Map hardware identifiers to readable names
        let deviceMap: [String: String] = [
            "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max",
            "iPad13,18": "iPad (10th gen)",
            "iPad13,19": "iPad (10th gen)",
            "iPad14,3": "iPad Pro 11-inch (4th gen)",
            "iPad14,4": "iPad Pro 11-inch (4th gen)",
            "iPad14,5": "iPad Pro 12.9-inch (6th gen)",
            "iPad14,6": "iPad Pro 12.9-inch (6th gen)",
            "i386": "iPhone Simulator",
            "x86_64": "iPhone Simulator",
            "arm64": "iPhone Simulator"
        ]
        
        return deviceMap[identifier] ?? identifier
    }
    
    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let dismiss: DismissAction
        
        init(dismiss: DismissAction) {
            self.dismiss = dismiss
        }
        
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            // Handle result (optional: show toast on send)
            if result == .sent {
                // TODO: Show toast "Email sent" (Story 8.3)
                print("✓ Email sent to support")
            } else if result == .cancelled {
                // User cancelled, no action needed
                print("Email cancelled")
            }
            
            dismiss()
        }
    }
}

// MARK: - Preview
#Preview {
    SettingsView()
        .environment(PaywallService.shared)
        .environment(ReviewService.shared)
        .environment(iCloudSyncService.shared)
}
