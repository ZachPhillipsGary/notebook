import Foundation
import CryptoKit
import Security

enum EncryptionError: Error {
    case encryptionFailed
    case decryptionFailed
    case keyGenerationFailed
    case keyStorageFailed
    case keyRetrievalFailed
}

class EncryptionManager {
    static let shared = EncryptionManager()

    private let keychainService = "com.encryptednotes.keys"
    private let masterKeyTag = "masterKey"

    private init() {
        // Ensure master key exists
        if getMasterKey() == nil {
            _ = try? generateAndStoreMasterKey()
        }
    }

    // MARK: - Master Key Management

    private func generateAndStoreMasterKey() throws -> SymmetricKey {
        let key = SymmetricKey(size: .bits256)
        let keyData = key.withUnsafeBytes { Data($0) }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: masterKeyTag,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw EncryptionError.keyStorageFailed
        }

        return key
    }

    private func getMasterKey() -> SymmetricKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: masterKeyTag,
            kSecReturnData as String: true
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let keyData = result as? Data else {
            return nil
        }

        return SymmetricKey(data: keyData)
    }

    // MARK: - Note-Specific Key Derivation

    private func deriveNoteKey(noteId: String) throws -> SymmetricKey {
        guard let masterKey = getMasterKey() else {
            throw EncryptionError.keyRetrievalFailed
        }

        let noteIdData = Data(noteId.utf8)
        let masterKeyData = masterKey.withUnsafeBytes { Data($0) }

        // Use HKDF to derive a note-specific key from master key
        let salt = Data("note-salt".utf8)
        let info = noteIdData

        let derivedKey = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: masterKeyData),
            salt: salt,
            info: info,
            outputByteCount: 32
        )

        return derivedKey
    }

    // MARK: - Encryption/Decryption

    func encrypt(_ data: Data, noteId: String) throws -> Data {
        let key = try deriveNoteKey(noteId: noteId)

        do {
            let sealedBox = try AES.GCM.seal(data, using: key)
            guard let combined = sealedBox.combined else {
                throw EncryptionError.encryptionFailed
            }
            return combined
        } catch {
            throw EncryptionError.encryptionFailed
        }
    }

    func decrypt(_ data: Data, noteId: String) throws -> Data {
        let key = try deriveNoteKey(noteId: noteId)

        do {
            let sealedBox = try AES.GCM.SealedBox(combined: data)
            let decryptedData = try AES.GCM.open(sealedBox, using: key)
            return decryptedData
        } catch {
            throw EncryptionError.decryptionFailed
        }
    }

    // MARK: - Key Export/Import for Multi-Device Sync

    func exportMasterKeyForSync() throws -> Data {
        guard let masterKey = getMasterKey() else {
            throw EncryptionError.keyRetrievalFailed
        }

        let keyData = masterKey.withUnsafeBytes { Data($0) }

        // In production, this should be encrypted with user's iCloud Keychain
        // or use CloudKit's CKRecord encryption
        return keyData
    }

    func importMasterKey(from data: Data) throws {
        let key = SymmetricKey(data: data)
        let keyData = key.withUnsafeBytes { Data($0) }

        // Delete existing key
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: masterKeyTag
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        // Store new key
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: masterKeyTag,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw EncryptionError.keyStorageFailed
        }
    }
}
