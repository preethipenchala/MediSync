//
//  MainTabView.swift
//  MedSync Pro - Main Navigation
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI

// MARK: - Main Tab View

struct MainTabView: View {
    @State private var selectedTab: Tab = .dashboard
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(Tab.dashboard)
            
            AppointmentListView()
                .tabItem {
                    Label("Appointments", systemImage: "calendar")
                }
                .tag(Tab.appointments)
            
            HealthVitalsView()
                .tabItem {
                    Label("Vitals", systemImage: "heart.fill")
                }
                .tag(Tab.vitals)
            
            PrescriptionListView()
                .tabItem {
                    Label("Prescriptions", systemImage: "pills.fill")
                }
                .tag(Tab.prescriptions)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(Tab.settings)
        }
        .tint(DSColors.primary)
    }
}

// MARK: - Tab Enum

enum Tab: Hashable {
    case dashboard
    case appointments
    case vitals
    case prescriptions
    case settings
}

// MARK: - Preview

#Preview {
    MainTabView()
        .environmentObject(AppCoordinator())
}
