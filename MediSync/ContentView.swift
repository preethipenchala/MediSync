//
//  ContentView.swift
//  MediSync
//
//  Root content view that manages authentication and onboarding flow.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    
    var body: some View {
        Group {
            if coordinator.showOnboarding {
                OnboardingView()
            } else if !coordinator.isLoggedIn {
                AuthView()
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut, value: coordinator.isLoggedIn)
        .animation(.easeInOut, value: coordinator.showOnboarding)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppCoordinator())
}
