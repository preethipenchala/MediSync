//
//  AppointmentListViewModel.swift
//  MedSync Pro - Features/Appointments
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import Combine

// MARK: - Appointment List ViewModel

@MainActor
final class AppointmentListViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var appointments: [Appointment] = []
    @Published var isLoading = false
    
    // MARK: - Computed Properties
    
    var upcomingAppointments: [Appointment] {
        appointments
            .filter { $0.isUpcoming }
            .sorted { $0.scheduledAt < $1.scheduledAt }
    }
    
    var pastAppointments: [Appointment] {
        appointments
            .filter { $0.isPast }
            .sorted { $0.scheduledAt > $1.scheduledAt }
    }
    
    // MARK: - Dependencies
    
    private let repository: AppointmentRepository
    
    // MARK: - Initialization
    
    init(repository: AppointmentRepository? = nil) {
        self.repository = repository ?? DependencyContainer.shared.appointmentRepository
    }
    
    // MARK: - Public Methods
    
    func loadAppointments() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            appointments = try await repository.fetchAppointments()
        } catch {
            print("❌ Failed to load appointments: \(error)")
        }
    }
    
    func cancelAppointment(_ appointment: Appointment) async {
        do {
            try await repository.cancelAppointment(id: appointment.id)
            await loadAppointments()
        } catch {
            print("❌ Failed to cancel appointment: \(error)")
        }
    }
}
