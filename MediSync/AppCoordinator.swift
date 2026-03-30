import Foundation
import Combine
import SwiftUI

/// App coordinator managing navigation state: splash → onboarding → auth → main.
final class AppCoordinator: ObservableObject {
    static let shared = AppCoordinator()

    @Published var selectedTab: Int = 0
    @Published var isLoggedIn: Bool = false
    @Published var showOnboarding: Bool = false
    @Published var showSplash: Bool = true
    @Published var currentUser: Patient? = nil

    // Exposed authentication token if needed
    private(set) var authToken: String? = nil

    // Make initializer internal so callers can do `AppCoordinator()`
    init() {}

    func signIn() {
        isLoggedIn = true
    }

    func signOut() {
        isLoggedIn = false
        currentUser = nil
        authToken = nil
    }

    func goToTab(_ index: Int) {
        selectedTab = index
    }

    // MARK: - App-specific helpers used in views

    func login(user: Patient, token: String) {
        currentUser = user
        authToken = token
        withAnimation {
            isLoggedIn = true
            showOnboarding = false
            showSplash = false
        }
    }

    func logout() {
        currentUser = nil
        authToken = nil
        withAnimation {
            isLoggedIn = false
            showSplash = false
        }
    }

    func completeOnboarding() {
        withAnimation {
            showOnboarding = false
        }
    }

    /// Called by SplashView after animation completes.
    /// - Parameter showOnboarding: true if this is a first launch.
    func completeSplash(showOnboarding: Bool) {
        withAnimation(.easeInOut(duration: 0.4)) {
            self.showOnboarding = showOnboarding
            self.showSplash = false
        }
    }

    /// Called when biometric auth succeeds on splash; resumes an existing session.
    func resumeSession() {
        withAnimation(.easeInOut(duration: 0.4)) {
            isLoggedIn = true
            showSplash = false
            showOnboarding = false
        }
    }
}
