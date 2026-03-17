//
//  KeychainManager.swift
//  MedSync Pro - Security Layer
//
//  Created by MedSync Team on 15/03/26.
//  HIPAA-compliant secure storage for sensitive data
//

import Foundation
import Security

// MARK: - Keychain Manager

@MainActor
final class KeychainManager {
    // MARK: - Singleton
    
    static let shared = KeychainManager()
    
    private init() {}
    
    // MARK: - Keys
    
    private enum Keys {
        static let authToken = "com.medsync.authToken"
        static let refreshToken = "com.medsync.refreshToken"
        static let userId = "com.medsync.userId"
        static let biometricEnabled = "com.medsync.biometricEnabled"
        static let encryptionKey = "com.medsync.encryptionKey"
    }
    
    // MARK: - Auth Token Management
    
    func saveAuthToken(_ token: String) {
        save(token, forKey: Keys.authToken)
    }
    
    func getAuthToken() -> String? {
        get(forKey: Keys.authToken)
    }
    
    func deleteAuthToken() {
        delete(forKey: Keys.authToken)
    }
    
    // MARK: - Refresh Token Management
    
    func saveRefreshToken(_ token: String) {
        save(token, forKey: Keys.refreshToken)
    }
    
    func getRefreshToken() -> String? {
        get(forKey: Keys.refreshToken)
    }
    
    func deleteRefreshToken() {
        delete(forKey: Keys.refreshToken)
    }
    
    // MARK: - User ID Management
    
    func saveUserId(_ userId: String) {
        save(userId, forKey: Keys.userId)
    }
    
    func getUserId() -> String? {
        get(forKey: Keys.userId)
    }
    
    func deleteUserId() {
        delete(forKey: Keys.userId)
    }
    
    // MARK: - Biometric Settings
    
    func setBiometricEnabled(_ enabled: Bool) {
        save(enabled ? "true" : "false", forKey: Keys.biometricEnabled)
    }
    
    func isBiometricEnabled() -> Bool {
        get(forKey: Keys.biometricEnabled) == "true"
    }
    
    // MARK: - Encryption Key Management
    
    func getOrCreateEncryptionKey() -> Data {
        if let existingKey = getData(forKey: Keys.encryptionKey) {
            return existingKey
        }
        
        // Generate new 256-bit encryption key
        var keyData = Data(count: 32)
        let result = keyData.withUnsafeMutableBytes {
            SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!)
        }
        
        guard result == errSecSuccess else {
            fatalError("Failed to generate encryption key")
        }
        
        saveData(keyData, forKey: Keys.encryptionKey)
        return keyData
    }
    
    // MARK: - Clear All Data
    
    func clearAll() {
        delete(forKey: Keys.authToken)
        delete(forKey: Keys.refreshToken)
        delete(forKey: Keys.userId)
        delete(forKey: Keys.biometricEnabled)
        // Note: Keep encryption key for data recovery
    }
    
    // MARK: - Private Methods
    
    private func save(_ value: String, forKey key: String) {
        guard let data = value.data(using: .utf8) else { return }
        saveData(data, forKey: key)
    }
    
    private func saveData(_ data: Data, forKey key: String) {
        // Delete existing item first
        delete(forKey: key)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status != errSecSuccess {
            print("❌ Keychain save failed for key: \(key), status: \(status)")
        }
    }
    
    private func get(forKey key: String) -> String? {
        guard let data = getData(forKey: key) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    private func getData(forKey key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess {
            return result as? Data
        }
        
        return nil
    }
    
    // MARK: - Public Data Access (for encrypted blobs)
    
    /// Save raw Data to Keychain (wrapper around private saveData)
    func saveDataPublic(_ data: Data, forKey key: String) {
        saveData(data, forKey: key)
    }
    
    /// Retrieve raw Data from Keychain
    func getDataPublic(forKey key: String) -> Data? {
        return getData(forKey: key)
    }
    
    private func delete(forKey key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Keychain Error

enum KeychainError: Error {
    case duplicateItem
    case unknown(OSStatus)
    case invalidData
    
    var localizedDescription: String {
        switch self {
        case .duplicateItem:
            return "Item already exists in keychain"
        case .unknown(let status):
            return "Keychain error with status: \(status)"
        case .invalidData:
            return "Invalid data format"
        }
    }
}
