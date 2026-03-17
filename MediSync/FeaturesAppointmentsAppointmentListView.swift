//
//  AppointmentListView.swift
//  MedSync Pro - Features/Appointments
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI

// MARK: - Appointment List View

struct AppointmentListView: View {
    @StateObject private var viewModel = AppointmentListViewModel()
    @State private var selectedSegment: AppointmentFilter = .upcoming
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segment control
                Picker("Filter", selection: $selectedSegment) {
                    Text("Upcoming").tag(AppointmentFilter.upcoming)
                    Text("Past").tag(AppointmentFilter.past)
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Appointments list
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxHeight: .infinity)
                } else if filteredAppointments.isEmpty {
                    EmptyStateView(
                        icon: "calendar.badge.exclamationmark",
                        title: "No Appointments",
                        message: selectedSegment == .upcoming
                            ? "You don't have any upcoming appointments"
                            : "You don't have any past appointments"
                    )
                } else {
                    List {
                        ForEach(filteredAppointments) { appointment in
                            AppointmentRow(appointment: appointment)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.loadAppointments()
                    }
                }
            }
            .navigationTitle("Appointments")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // Navigate to booking
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(DSColors.primary)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search appointments")
            .task {
                await viewModel.loadAppointments()
            }
        }
    }
    
    private var filteredAppointments: [Appointment] {
        let filtered = selectedSegment == .upcoming
            ? viewModel.upcomingAppointments
            : viewModel.pastAppointments
        
        if searchText.isEmpty {
            return filtered
        } else {
            return filtered.filter {
                $0.doctorName.localizedCaseInsensitiveContains(searchText) ||
                $0.specialization.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
}

// MARK: - Appointment Row

struct AppointmentRow: View {
    let appointment: Appointment
    
    var body: some View {
        HStack(spacing: 16) {
            // Doctor avatar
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
                    Text(appointment.doctorName.prefix(1))
                        .font(DSFonts.titleLarge)
                        .foregroundColor(.white)
                )
            
            // Appointment details
            VStack(alignment: .leading, spacing: 6) {
                Text(appointment.doctorName)
                    .font(DSFonts.bodyLarge)
                    .fontWeight(.semibold)
                    .foregroundColor(DSColors.text)
                
                Text(appointment.specialization)
                    .font(DSFonts.bodyMedium)
                    .foregroundColor(DSColors.textSecondary)
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                        Text(appointment.scheduledAt, style: .date)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                        Text(appointment.scheduledAt, style: .time)
                    }
                }
                .font(DSFonts.bodySmall)
                .foregroundColor(DSColors.textSecondary)
            }
            
            Spacer()
            
            // Type badge
            VStack(spacing: 8) {
                Image(systemName: appointment.type.icon)
                    .foregroundColor(appointment.type.color)
                    .font(.title3)
                
                if appointment.status != .upcoming {
                    Image(systemName: appointment.status.icon)
                        .foregroundColor(appointment.status.color)
                        .font(.caption)
                }
            }
        }
        .padding()
        .background(DSColors.surfaceElevated)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        .accessibilityIdentifier("appointment_row_\(appointment.id.uuidString)")
        .accessibleAppointment(appointment)
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundColor(DSColors.textSecondary.opacity(0.5))
            
            Text(title)
                .font(DSFonts.titleLarge)
                .foregroundColor(DSColors.text)
            
            Text(message)
                .font(DSFonts.bodyMedium)
                .foregroundColor(DSColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxHeight: .infinity)
    }
}

// MARK: - Appointment Filter

enum AppointmentFilter {
    case upcoming
    case past
}

// MARK: - Preview

#Preview {
    AppointmentListView()
}
