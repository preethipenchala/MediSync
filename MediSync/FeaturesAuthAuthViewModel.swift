//
//  AuthViewModel.swift
//  MedSync Pro - Features/Auth
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Auth ViewModel

@MainActor
final class AuthViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var isLoading = false
    @Published var isAuthenticated = false
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var currentUser: Patient?
    @Published var authToken: String?
    
    // MARK: - Dependencies
    
    private let loginUseCase: LoginUseCase
    private let biometricAuthManager = BiometricAuthManager.shared
    private let keychainManager = KeychainManager.shared
    
    // MARK: - Initialization
    
    init(loginUseCase: LoginUseCase? = nil) {
        self.loginUseCase = loginUseCase ?? DependencyContainer.shared.loginUseCase
    }
    
    // MARK: - Public Methods
    
    func login(email: String, password: String) async {
        // Validation
        guard !email.isEmpty, !password.isEmpty else {
            showErrorMessage("Please enter email and password")
            return
        }
        
        guard email.contains("@") else {
            showErrorMessage("Please enter a valid email address")
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let (user, token) = try await loginUseCase.execute(email: email, password: password)
            
            currentUser = user
            authToken = token
            isAuthenticated = true
            
            print("✅ Login successful for user: \(user.fullName)")
        } catch {
            showErrorMessage(error.localizedDescription)
        }
    }
    
    func register(patient: Patient, password: String) async {
        // Validation
        guard !patient.fullName.isEmpty else {
            showErrorMessage("Please enter your full name")
            return
        }
        
        guard patient.email.contains("@") else {
            showErrorMessage("Please enter a valid email address")
            return
        }
        
        guard password.count >= 6 else {
            showErrorMessage("Password must be at least 6 characters")
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Use auth repository directly for registration
            let repository = DependencyContainer.shared.authRepository
            let (user, token) = try await repository.register(patient: patient, password: password)
            
            currentUser = user
            authToken = token
            isAuthenticated = true
            
            print("✅ Registration successful for user: \(user.fullName)")
        } catch {
            showErrorMessage(error.localizedDescription)
        }
    }
    
    func authenticateWithBiometric() async {
        do {
            let success = try await biometricAuthManager.authenticate(reason: "Login to MedSync Pro")
            
            if success {
                // Auto-login with saved credentials
                if let userId = keychainManager.getUserId() {
                    // In production, this would fetch the user from the API
                    currentUser = Patient.mockPatient
                    authToken = keychainManager.getAuthToken()
                    isAuthenticated = true
                    print("✅ Biometric authentication successful")
                }
            }
        } catch let error as BiometricError {
            // Don't show error for user cancellation
            switch error {
            case .userCancel:
                break
            default:
                showErrorMessage(error.localizedDescription)
            }
        } catch {
            showErrorMessage("Biometric authentication failed")
        }
    }
    
    func logout() async {
        do {
            let logoutUseCase = DependencyContainer.shared.logoutUseCase
            try await logoutUseCase.execute()
            
            currentUser = nil
            authToken = nil
            isAuthenticated = false
            
            print("✅ Logout successful")
        } catch {
            showErrorMessage("Logout failed: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Private Methods
    
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
}
