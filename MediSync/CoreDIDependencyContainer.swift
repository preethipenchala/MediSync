//
//  DependencyContainer.swift
//  MedSync Pro - Dependency Injection
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation

// MARK: - Dependency Container

@MainActor
final class DependencyContainer {
    // MARK: - Singleton
    
    static let shared = DependencyContainer()
    
    private init() {}
    
    // MARK: - Services
    
    private(set) lazy var keychainManager = KeychainManager.shared
    private(set) lazy var biometricAuthManager = BiometricAuthManager.shared
    private(set) lazy var healthKitManager = HealthKitManager.shared
    private(set) lazy var apiClient: APIClient = APIClientImpl()
    
    // MARK: - Repositories
    
    private(set) lazy var authRepository: AuthRepository = AuthRepositoryImpl(apiClient: apiClient)
    private(set) lazy var appointmentRepository: AppointmentRepository = AppointmentRepositoryImpl(apiClient: apiClient)
    private(set) lazy var vitalRepository: VitalRepository = VitalRepositoryImpl(healthKitManager: healthKitManager)
    private(set) lazy var prescriptionRepository: PrescriptionRepository = PrescriptionRepositoryImpl(apiClient: apiClient)
    
    // MARK: - Use Cases
    
    private(set) lazy var loginUseCase = LoginUseCase(repository: authRepository)
    private(set) lazy var logoutUseCase = LogoutUseCase(repository: authRepository)
    private(set) lazy var fetchAppointmentsUseCase = FetchAppointmentsUseCase(repository: appointmentRepository)
    private(set) lazy var bookAppointmentUseCase = BookAppointmentUseCase(repository: appointmentRepository)
    private(set) lazy var fetchVitalsUseCase = FetchVitalsUseCase(repository: vitalRepository)
    
    // MARK: - Registration
    
    func register() {
        // Dependencies are lazily instantiated
        print("✅ Dependency Container initialized")
    }
}

// MARK: - Repository Protocols

protocol AuthRepository: Sendable {
    func login(email: String, password: String) async throws -> (Patient, String)
    func register(patient: Patient, password: String) async throws -> (Patient, String)
    func logout() async throws
    func refreshToken() async throws -> String
}

protocol AppointmentRepository: Sendable {
    func fetchAppointments() async throws -> [Appointment]
    func bookAppointment(_ appointment: Appointment) async throws -> Appointment
    func cancelAppointment(id: UUID) async throws
    func fetchDoctors(specialization: String?) async throws -> [Doctor]
}

protocol VitalRepository: Sendable {
    func fetchVitalReadings(type: VitalType, days: Int) async throws -> [VitalReading]
    func saveVitalReading(_ reading: VitalReading) async throws
    func requestHealthKitAuthorization() async throws
}

protocol PrescriptionRepository: Sendable {
    func fetchPrescriptions() async throws -> [Prescription]
    func fetchPrescription(id: UUID) async throws -> Prescription
}

// MARK: - Use Case Implementations

final class LoginUseCase {
    let repository: AuthRepository
    
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    func execute(email: String, password: String) async throws -> (Patient, String) {
        try await repository.login(email: email, password: password)
    }
}

final class LogoutUseCase {
    let repository: AuthRepository
    
    init(repository: AuthRepository) {
        self.repository = repository
    }
    
    func execute() async throws {
        try await repository.logout()
    }
}

final class FetchAppointmentsUseCase {
    let repository: AppointmentRepository
    
    init(repository: AppointmentRepository) {
        self.repository = repository
    }
    
    func execute() async throws -> [Appointment] {
        try await repository.fetchAppointments()
    }
}

final class BookAppointmentUseCase {
    let repository: AppointmentRepository
    
    init(repository: AppointmentRepository) {
        self.repository = repository
    }
    
    func execute(_ appointment: Appointment) async throws -> Appointment {
        try await repository.bookAppointment(appointment)
    }
}

final class FetchVitalsUseCase {
    let repository: VitalRepository
    
    init(repository: VitalRepository) {
        self.repository = repository
    }
    
    func execute(type: VitalType, days: Int) async throws -> [VitalReading] {
        try await repository.fetchVitalReadings(type: type, days: days)
    }
}
