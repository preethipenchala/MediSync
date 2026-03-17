//
//  SettingsView.swift
//  MedSync Pro - Features/Settings
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI
import Combine

// MARK: - Settings View

struct SettingsView: View {
    @EnvironmentObject var coordinator: AppCoordinator
    @StateObject private var viewModel = SettingsViewModel()
    @State private var showLogoutAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                // Profile Section
                Section {
                    if let user = coordinator.currentUser {
                        HStack(spacing: 16) {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [DSColors.primary, DSColors.secondary],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Text(user.fullName.prefix(1))
                                        .font(DSFonts.headlineSmall)
                                        .foregroundColor(.white)
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.fullName)
                                    .font(DSFonts.titleMedium)
                                    .foregroundColor(DSColors.text)
                                
                                Text(user.email)
                                    .font(DSFonts.bodyMedium)
                                    .foregroundColor(DSColors.textSecondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                } header: {
                    Text("Profile")
                }
                
                // Health Data Section
                Section {
                    NavigationLink {
                        Text("HealthKit Settings")
                    } label: {
                        SettingsRow(
                            icon: "heart.text.square.fill",
                            title: "HealthKit Integration",
                            iconColor: .red
                        )
                    }
                    
                    Toggle(isOn: $viewModel.healthDataSync) {
                        SettingsRow(
                            icon: "arrow.triangle.2.circlepath",
                            title: "Auto Sync Vitals",
                            iconColor: .blue
                        )
                    }
                } header: {
                    Text("Health Data")
                }
                
                // Security Section
                Section {
                    if BiometricAuthManager.shared.isAvailable {
                        Toggle(isOn: $viewModel.biometricEnabled) {
                            SettingsRow(
                                icon: BiometricAuthManager.shared.biometricType.icon,
                                title: BiometricAuthManager.shared.biometricType.displayName,
                                iconColor: .purple
                            )
                        }
                    }
                    
                    NavigationLink {
                        Text("Privacy Settings")
                    } label: {
                        SettingsRow(
                            icon: "lock.shield.fill",
                            title: "Privacy & Security",
                            iconColor: .green
                        )
                    }
                } header: {
                    Text("Security")
                }
                
                // Notifications Section
                Section {
                    Toggle(isOn: $viewModel.appointmentReminders) {
                        SettingsRow(
                            icon: "bell.fill",
                            title: "Appointment Reminders",
                            iconColor: .orange
                        )
                    }
                    
                    Toggle(isOn: $viewModel.medicationReminders) {
                        SettingsRow(
                            icon: "pills.fill",
                            title: "Medication Reminders",
                            iconColor: .cyan
                        )
                    }
                } header: {
                    Text("Notifications")
                }
                
                // App Section
                Section {
                    NavigationLink {
                        Text("About")
                    } label: {
                        SettingsRow(
                            icon: "info.circle.fill",
                            title: "About MedSync Pro",
                            iconColor: .gray
                        )
                    }
                    
                    NavigationLink {
                        Text("Help & Support")
                    } label: {
                        SettingsRow(
                            icon: "questionmark.circle.fill",
                            title: "Help & Support",
                            iconColor: .blue
                        )
                    }
                } header: {
                    Text("App")
                }
                
                // Logout Section
                Section {
                    Button {
                        showLogoutAlert = true
                    } label: {
                        SettingsRow(
                            icon: "rectangle.portrait.and.arrow.right.fill",
                            title: "Logout",
                            iconColor: .red
                        )
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Logout", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Logout", role: .destructive) {
                    Task {
                        await viewModel.logout()
                        coordinator.logout()
                    }
                }
            } message: {
                Text("Are you sure you want to logout?")
            }
        }
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let title: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 28)
            
            Text(title)
                .font(DSFonts.bodyLarge)
                .foregroundColor(DSColors.text)
        }
    }
}

// MARK: - View Model

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var biometricEnabled = false
    @Published var healthDataSync = true
    @Published var appointmentReminders = true
    @Published var medicationReminders = true
    
    private let biometricManager = BiometricAuthManager.shared
    
    init() {
        biometricEnabled = biometricManager.isBiometricEnabled()
    }
    
    func logout() async {
        do {
            let logoutUseCase = DependencyContainer.shared.logoutUseCase
            try await logoutUseCase.execute()
        } catch {
            print("❌ Logout failed: \(error)")
        }
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
        .environmentObject(AppCoordinator())
}
