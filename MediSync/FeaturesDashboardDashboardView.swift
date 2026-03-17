//
//  DashboardView.swift
//  MedSync Pro - Features/Dashboard
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI

// MARK: - Dashboard View

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var showBookAppointment = false
    @State private var showSymptomChecker = false
    @State private var showMedicalRecords = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Greeting Card
                    GreetingCardView(userName: coordinator.currentUser?.fullName ?? "User")
                    
                    // Next Appointment Card
                    if let nextAppointment = viewModel.nextAppointment {
                        NextAppointmentCard(appointment: nextAppointment)
                    }
                    
                    // Vitals Summary
                    VitalsSummarySection(vitals: viewModel.vitalsSummary)
                    
                    // Quick Actions
                    QuickActionsSection(
                        onBookAppointment: { showBookAppointment = true },
                        onSymptomCheck: { showSymptomChecker = true },
                        onMedicalRecords: { showMedicalRecords = true },
                        onPrescriptions: { /* Tab switch handled by coordinator */ }
                    )
                    
                    // Health Tip of the Day
                    HealthTipCard(tip: viewModel.healthTip)
                }
                .padding()
            }
            .background(DSColors.background)
            .navigationTitle("Dashboard")
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.loadData()
            }
            .sheet(isPresented: $showBookAppointment) {
                BookAppointmentView()
            }
            .sheet(isPresented: $showSymptomChecker) {
                SymptomCheckerView()
            }
            .sheet(isPresented: $showMedicalRecords) {
                MedicalRecordsView()
            }
        }
    }
}

// MARK: - Greeting Card View

struct GreetingCardView: View {
    let userName: String
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greeting)
                .font(DSFonts.titleLarge)
                .foregroundColor(DSColors.textSecondary)
            
            Text(userName)
                .font(DSFonts.headlineMedium)
                .foregroundColor(DSColors.text)
            
            Text("How are you feeling today?")
                .font(DSFonts.bodyMedium)
                .foregroundColor(DSColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            LinearGradient(
                colors: [DSColors.primary.opacity(0.1), DSColors.secondary.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
}

// MARK: - Next Appointment Card

struct NextAppointmentCard: View {
    let appointment: DomainAppointment
    
    private var timeUntilAppointment: String {
        let components = Calendar.current.dateComponents(
            [.day, .hour, .minute],
            from: Date(),
            to: appointment.scheduledAt
        )
        
        if let days = components.day, days > 0 {
            return "\(days) day\(days == 1 ? "" : "s")"
        } else if let hours = components.hour, hours > 0 {
            return "\(hours) hour\(hours == 1 ? "" : "s")"
        } else if let minutes = components.minute {
            return "\(minutes) minute\(minutes == 1 ? "" : "s")"
        }
        return "Soon"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Next Appointment")
                    .font(DSFonts.titleMedium)
                    .foregroundColor(DSColors.text)
                
                Spacer()
                
                Image(systemName: appointment.type.icon)
                    .foregroundColor(appointment.type.color)
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(appointment.doctorName)
                        .font(DSFonts.bodyLarge)
                        .fontWeight(.semibold)
                        .foregroundColor(DSColors.text)
                    
                    Text(appointment.specialization)
                        .font(DSFonts.bodyMedium)
                        .foregroundColor(DSColors.textSecondary)
                    
                    HStack {
                        Image(systemName: "clock")
                        Text(appointment.scheduledAt, style: .date)
                        Text("•")
                        Text(appointment.scheduledAt, style: .time)
                    }
                    .font(DSFonts.bodySmall)
                    .foregroundColor(DSColors.textSecondary)
                }
                
                Spacer()
                
                VStack {
                    Text("in")
                        .font(DSFonts.caption)
                        .foregroundColor(DSColors.textSecondary)
                    Text(timeUntilAppointment)
                        .font(DSFonts.titleMedium)
                        .fontWeight(.bold)
                        .foregroundColor(DSColors.primary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .padding()
        .background(DSColors.surfaceElevated)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

// MARK: - Vitals Summary Section

struct VitalsSummarySection: View {
    let vitals: [VitalSummary]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Health Vitals")
                .font(DSFonts.titleMedium)
                .foregroundColor(DSColors.text)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                ForEach(vitals.prefix(4)) { vital in
                    VitalCardCompact(vital: vital)
                }
            }
        }
    }
}

// MARK: - Vital Card Compact

struct VitalCardCompact: View {
    let vital: VitalSummary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: vital.type.icon)
                    .foregroundColor(vital.type.uiColor)
                
                Spacer()
                
                Image(systemName: vital.trend.icon)
                    .foregroundColor(vital.trend.uiColor)
                    .font(.caption)
            }
            
            Text(String(format: "%.0f", vital.currentValue))
                .font(DSFonts.vitalValue.monospacedDigit())
                .foregroundColor(DSColors.text)
            
            Text(vital.type.rawValue)
                .font(DSFonts.caption)
                .foregroundColor(DSColors.textSecondary)
                .lineLimit(1)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColors.surfaceElevated)
        .cornerRadius(12)
    }
}

// MARK: - Quick Actions Section

struct QuickActionsSection: View {
    var onBookAppointment: () -> Void = {}
    var onSymptomCheck: () -> Void = {}
    var onMedicalRecords: () -> Void = {}
    var onPrescriptions: () -> Void = {}
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(DSFonts.titleMedium)
                .foregroundColor(DSColors.text)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                QuickActionCard(
                    title: "Book Appointment",
                    icon: "calendar.badge.plus",
                    color: .blue,
                    action: onBookAppointment
                )
                
                QuickActionCard(
                    title: "Symptom Check",
                    icon: "brain.head.profile",
                    color: .purple,
                    action: onSymptomCheck
                )
                
                QuickActionCard(
                    title: "Medical Records",
                    icon: "doc.text.fill",
                    color: .green,
                    action: onMedicalRecords
                )
                
                QuickActionCard(
                    title: "Prescriptions",
                    icon: "pills.fill",
                    color: .orange,
                    action: onPrescriptions
                )
            }
        }
    }
}

// MARK: - Quick Action Card

struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    var action: () -> Void = {}
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(color)
                
                Text(title)
                    .font(DSFonts.bodyMedium)
                    .foregroundColor(DSColors.text)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(DSColors.surfaceElevated)
            .cornerRadius(12)
        }
        .accessibilityLabel(title)
    }
}

// MARK: - Health Tip Card

struct HealthTipCard: View {
    let tip: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                
                Text("Health Tip of the Day")
                    .font(DSFonts.titleSmall)
                    .foregroundColor(DSColors.text)
            }
            
            Text(tip)
                .font(DSFonts.bodyMedium)
                .foregroundColor(DSColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.yellow.opacity(0.1), Color.orange.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
}

// MARK: - Preview

#Preview {
    DashboardView()
        .environmentObject(AppCoordinator())
}
