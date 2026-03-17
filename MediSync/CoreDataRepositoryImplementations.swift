//
//  RepositoryImplementations.swift
//  MedSync Pro - Data Layer
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - Auth Repository Implementation

actor AuthRepositoryImpl: AuthRepository {
    private let apiClient: APIClient
    private let keychainManager = KeychainManager.shared
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func login(email: String, password: String) async throws -> (Patient, String) {
        // In production, this would call the real API
        // For development, return mock data
        let mockPatient = Patient.mockPatient
        let mockToken = "mock_auth_token_\(UUID().uuidString)"
        
        // Simulate API delay
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // Save token
        await keychainManager.saveAuthToken(mockToken)
        await keychainManager.saveUserId(mockPatient.id.uuidString)
        
        return (mockPatient, mockToken)
    }
    
    func register(patient: Patient, password: String) async throws -> (Patient, String) {
        // Mock implementation
        let mockToken = "mock_auth_token_\(UUID().uuidString)"
        
        try await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
        
        await keychainManager.saveAuthToken(mockToken)
        await keychainManager.saveUserId(patient.id.uuidString)
        
        return (patient, mockToken)
    }
    
    func logout() async throws {
        await keychainManager.clearAll()
    }
    
    func refreshToken() async throws -> String {
        let newToken = "mock_refreshed_token_\(UUID().uuidString)"
        await keychainManager.saveAuthToken(newToken)
        return newToken
    }
}

// MARK: - Appointment Repository Implementation

actor AppointmentRepositoryImpl: AppointmentRepository {
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func fetchAppointments() async throws -> [Appointment] {
        // In development, return mock data
        try await Task.sleep(nanoseconds: 800_000_000)
        return Appointment.mockAppointments
    }
    
    func bookAppointment(_ appointment: Appointment) async throws -> Appointment {
        try await Task.sleep(nanoseconds: 1_200_000_000)
        return appointment
    }
    
    func cancelAppointment(id: UUID) async throws {
        try await Task.sleep(nanoseconds: 500_000_000)
    }
    
    func fetchDoctors(specialization: String? = nil) async throws -> [Doctor] {
        try await Task.sleep(nanoseconds: 600_000_000)
        
        if let spec = specialization {
            return Doctor.mockDoctors.filter { $0.specialization == spec }
        }
        return Doctor.mockDoctors
    }
}

// MARK: - Vital Repository Implementation

actor VitalRepositoryImpl: VitalRepository {
    private let healthKitManager: HealthKitManager
    
    init(healthKitManager: HealthKitManager) {
        self.healthKitManager = healthKitManager
    }
    
    func fetchVitalReadings(type: VitalType, days: Int) async throws -> [VitalReading] {
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        
        do {
            return try await healthKitManager.fetchVitalReadings(
                type: type,
                startDate: startDate
            )
        } catch {
            // Fallback to mock data if HealthKit is not available
            print("⚠️ HealthKit not available, using mock data")
            return VitalReading.mockReadings(for: type, days: days)
        }
    }
    
    func saveVitalReading(_ reading: VitalReading) async throws {
        do {
            try await healthKitManager.saveVitalReading(reading)
        } catch {
            print("⚠️ Failed to save to HealthKit: \(error)")
            // In production, might want to save locally and sync later
        }
    }
    
    func requestHealthKitAuthorization() async throws {
        try await healthKitManager.requestAuthorization()
    }
}

// MARK: - Prescription Repository Implementation

actor PrescriptionRepositoryImpl: PrescriptionRepository {
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func fetchPrescriptions() async throws -> [Prescription] {
        try await Task.sleep(nanoseconds: 700_000_000)
        return Prescription.mockPrescriptions
    }
    
    func fetchPrescription(id: UUID) async throws -> Prescription {
        try await Task.sleep(nanoseconds: 500_000_000)
        guard let prescription = Prescription.mockPrescriptions.first(where: { $0.id == id }) else {
            throw NetworkError.notFound
        }
        return prescription
    }
}
