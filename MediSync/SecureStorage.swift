import Foundation
import CryptoKit

/// SecureStorage: AES-GCM encrypt/decrypt wrapper using a symmetric key stored in KeychainManager.
/// This provides an extra-at-rest encryption layer for sensitive blobs (PHI, cached data).
struct SecureStorage {
    private init() {}

    static func encryptAndEncode(_ plain: Data) throws -> Data {
        let keyData = KeychainManager.shared.getOrCreateEncryptionKey()
        let symmetricKey = SymmetricKey(data: keyData)
        let sealedBox = try AES.GCM.seal(plain, using: symmetricKey)
        // store combined: nonce + ciphertext + tag
        return sealedBox.combined ?? Data()
    }

    static func decodeAndDecrypt(_ combined: Data) throws -> Data {
        let keyData = KeychainManager.shared.getOrCreateEncryptionKey()
        let symmetricKey = SymmetricKey(data: keyData)
        let box = try AES.GCM.SealedBox(combined: combined)
        let decrypted = try AES.GCM.open(box, using: symmetricKey)
        return decrypted
    }

    // Convenience helpers for String
    static func saveString(_ value: String, forKey key: String) {
        guard let data = value.data(using: .utf8) else { return }
        do {
            let encrypted = try encryptAndEncode(data)
            KeychainManager.shared.saveDataPublic(encrypted, forKey: key)
        } catch {
            print("❌ SecureStorage: encrypt failed: \(error)")
        }
    }

    static func getString(forKey key: String) -> String? {
        guard let encrypted = KeychainManager.shared.getDataPublic(forKey: key) else { return nil }
        do {
            let decrypted = try decodeAndDecrypt(encrypted)
            return String(data: decrypted, encoding: .utf8)
        } catch {
            print("❌ SecureStorage: decrypt failed: \(error)")
            return nil
        }
    }
}
