import Foundation
import Combine
import SwiftUI

/// Minimal app coordinator to satisfy EnvironmentObject references.
/// Add more navigation/state logic here as needed.
final class AppCoordinator: ObservableObject {
    static let shared = AppCoordinator()

    @Published var selectedTab: Int = 0
    @Published var isLoggedIn: Bool = false
    @Published var showOnboarding: Bool = false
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
        }
    }

    func logout() {
        // Clear any auth state
        currentUser = nil
        authToken = nil
        withAnimation {
            isLoggedIn = false
        }
    }

    func completeOnboarding() {
        withAnimation {
            showOnboarding = false
        }
    }
}
