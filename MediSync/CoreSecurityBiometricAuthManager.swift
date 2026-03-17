//
//  BiometricAuthManager.swift
//  MedSync Pro - Security Layer
//
//  Created by MedSync Team on 15/03/26.
//

import Foundation
import LocalAuthentication
import Combine

// MARK: - Biometric Auth Manager

@MainActor
final class BiometricAuthManager: ObservableObject {
    // MARK: - Singleton
    
    static let shared = BiometricAuthManager()
    
    // MARK: - Published Properties
    
    @Published var biometricType: BiometricType = .none
    @Published var isAvailable: Bool = false
    
    // MARK: - Private Properties
    
    private let context = LAContext()
    private let keychainManager = KeychainManager.shared
    
    // MARK: - Initialization
    
    private init() {
        checkBiometricAvailability()
    }
    
    // MARK: - Public Methods
    
    func checkBiometricAvailability() {
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            isAvailable = true
            
            switch context.biometryType {
            case .faceID:
                biometricType = .faceID
            case .touchID:
                biometricType = .touchID
            case .opticID:
                biometricType = .opticID
            case .none:
                biometricType = .none
            @unknown default:
                biometricType = .none
            }
        } else {
            isAvailable = false
            biometricType = .none
            
            if let error = error {
                print("❌ Biometric authentication not available: \(error.localizedDescription)")
            }
        }
    }
    
    func authenticate(reason: String = "Authenticate to access MedSync Pro") async throws -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Use Passcode"
        context.localizedFallbackTitle = "Enter Passcode"
        
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            if let error = error {
                throw BiometricError.authenticationFailed(error.localizedDescription)
            }
            throw BiometricError.notAvailable
        }
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            return success
        } catch let error as LAError {
            throw BiometricError.from(laError: error)
        }
    }
    
    func authenticateWithPasscode(reason: String = "Authenticate to access MedSync Pro") async throws -> Bool {
        let context = LAContext()
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            return success
        } catch let error as LAError {
            throw BiometricError.from(laError: error)
        }
    }
    
    func enableBiometric() {
        keychainManager.setBiometricEnabled(true)
    }
    
    func disableBiometric() {
        keychainManager.setBiometricEnabled(false)
    }
    
    func isBiometricEnabled() -> Bool {
        keychainManager.isBiometricEnabled()
    }
}

// MARK: - Biometric Type

enum BiometricType {
    case none
    case touchID
    case faceID
    case opticID
    
    var displayName: String {
        switch self {
        case .none: return "None"
        case .touchID: return "Touch ID"
        case .faceID: return "Face ID"
        case .opticID: return "Optic ID"
        }
    }
    
    var icon: String {
        switch self {
        case .none: return "lock.fill"
        case .touchID: return "touchid"
        case .faceID: return "faceid"
        case .opticID: return "opticid"
        }
    }
}

// MARK: - Biometric Error

enum BiometricError: Error, LocalizedError {
    case notAvailable
    case authenticationFailed(String)
    case userCancel
    case userFallback
    case systemCancel
    case passcodeNotSet
    case biometryNotAvailable
    case biometryNotEnrolled
    case biometryLockout
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "Biometric authentication is not available on this device"
        case .authenticationFailed(let reason):
            return "Authentication failed: \(reason)"
        case .userCancel:
            return "User cancelled authentication"
        case .userFallback:
            return "User chose to use passcode"
        case .systemCancel:
            return "System cancelled authentication"
        case .passcodeNotSet:
            return "Passcode is not set on this device"
        case .biometryNotAvailable:
            return "Biometry is not available"
        case .biometryNotEnrolled:
            return "No biometric data is enrolled"
        case .biometryLockout:
            return "Biometry is locked out due to too many failed attempts"
        case .unknown:
            return "An unknown error occurred"
        }
    }
    
    static func from(laError: LAError) -> BiometricError {
        switch laError.code {
        case .authenticationFailed:
            return .authenticationFailed("Invalid credentials")
        case .userCancel:
            return .userCancel
        case .userFallback:
            return .userFallback
        case .systemCancel:
            return .systemCancel
        case .passcodeNotSet:
            return .passcodeNotSet
        case .biometryNotAvailable:
            return .biometryNotAvailable
        case .biometryNotEnrolled:
            return .biometryNotEnrolled
        case .biometryLockout:
            return .biometryLockout
        default:
            return .unknown
        }
    }
}
