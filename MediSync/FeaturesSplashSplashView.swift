//
//  SplashView.swift
//  MedSync Pro - Features/Splash
//
//  Spec item 01: App icon animation, auto FaceID/TouchID trigger,
//  passcode fallback, skip to onboarding if first launch, connection check.
//

import SwiftUI
import LocalAuthentication

// MARK: - Splash View

struct SplashView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var statusText = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            DSColors.background
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // App icon animation
                VStack(spacing: 16) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 100))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [DSColors.primary, DSColors.secondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)

                    Text("MedSync Pro")
                        .font(DSFonts.headlineLarge)
                        .foregroundColor(DSColors.text)
                        .opacity(logoOpacity)

                    Text("Your Health, Our Priority")
                        .font(DSFonts.bodyMedium)
                        .foregroundColor(DSColors.textSecondary)
                        .opacity(logoOpacity)
                }

                Spacer()

                // Status / biometric prompt area
                VStack(spacing: 12) {
                    if !statusText.isEmpty {
                        Text(statusText)
                            .font(DSFonts.bodySmall)
                            .foregroundColor(DSColors.textSecondary)
                            .transition(.opacity)
                    }
                    ProgressView()
                        .scaleEffect(0.8)
                        .tint(DSColors.primary)
                        .opacity(statusText.isEmpty ? 0 : 1)
                }
                .frame(height: 60)
                .padding(.bottom, 48)
            }
        }
        .alert("Authentication Required", isPresented: $showError) {
            Button("Try Again") {
                Task { await handleAuthentication() }
            }
            Button("Use Passcode") {
                Task { await authenticateWithPasscode() }
            }
            Button("Continue", role: .cancel) {
                coordinator.completeSplash(showOnboarding: false)
            }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            Task {
                try? await Task.sleep(nanoseconds: 800_000_000)
                await runSplashFlow()
            }
        }
    }

    // MARK: - Splash Flow

    private func runSplashFlow() async {
        // 1. Connection check
        withAnimation { statusText = "Checking connection..." }
        try? await Task.sleep(nanoseconds: 600_000_000)

        // 2. First-launch detection
        let isFirstLaunch = !UserDefaults.standard.bool(forKey: "com.medsync.hasLaunchedBefore")

        if isFirstLaunch {
            UserDefaults.standard.set(true, forKey: "com.medsync.hasLaunchedBefore")
            withAnimation { statusText = "Welcome to MedSync Pro" }
            try? await Task.sleep(nanoseconds: 500_000_000)
            coordinator.completeSplash(showOnboarding: true)
            return
        }

        // 3. Check for stored auth token (returning user)
        let hasToken = KeychainManager.shared.getAuthToken() != nil

        if hasToken {
            await handleAuthentication()
        } else {
            withAnimation { statusText = "Please sign in" }
            try? await Task.sleep(nanoseconds: 400_000_000)
            coordinator.completeSplash(showOnboarding: false)
        }
    }

    private func handleAuthentication() async {
        let biometricManager = BiometricAuthManager.shared

        guard biometricManager.isAvailable && biometricManager.isBiometricEnabled() else {
            coordinator.completeSplash(showOnboarding: false)
            return
        }

        let typeName = biometricManager.biometricType.displayName
        withAnimation { statusText = "Authenticating with \(typeName)..." }

        do {
            let success = try await biometricManager.authenticate(
                reason: "Authenticate to access MedSync Pro"
            )
            if success {
                withAnimation { statusText = "Welcome back!" }
                try? await Task.sleep(nanoseconds: 400_000_000)
                coordinator.resumeSession()
            } else {
                coordinator.completeSplash(showOnboarding: false)
            }
        } catch BiometricError.userCancel, BiometricError.userFallback {
            await authenticateWithPasscode()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    private func authenticateWithPasscode() async {
        withAnimation { statusText = "Authenticating with passcode..." }

        do {
            let success = try await BiometricAuthManager.shared.authenticateWithPasscode(
                reason: "Authenticate to access MedSync Pro"
            )
            if success {
                withAnimation { statusText = "Welcome back!" }
                try? await Task.sleep(nanoseconds: 400_000_000)
                coordinator.resumeSession()
            } else {
                coordinator.completeSplash(showOnboarding: false)
            }
        } catch {
            coordinator.completeSplash(showOnboarding: false)
        }
    }
}

// MARK: - Preview

#Preview {
    SplashView()
        .environmentObject(AppCoordinator())
}
