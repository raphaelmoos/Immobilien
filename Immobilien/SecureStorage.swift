import Foundation
import CryptoKit
import Security

/// Provides AES-GCM encryption/decryption for sensitive fields stored in SwiftData.
///
/// The symmetric key is generated once and stored securely in the macOS Keychain.
/// Use `SecureStorage.encrypt(_:)` before persisting sensitive strings and
/// `SecureStorage.decrypt(_:)` when reading them back.
///
/// HIGH-03 mitigation: encrypts data at the application layer so that even if
/// the SwiftData SQLite store is accessed directly on disk, sensitive values
/// (addresses, prices, notes, contact details) remain ciphertext.
enum SecureStorage {

    private static let keychainService = "de.immobilien-verwalter.datakey"
    private static let keychainAccount = "swiftdata-encryption-key"

    // MARK: - Public API

    /// Encrypts a plain-text string. Returns the base64-encoded ciphertext, or `nil` on failure.
    static func encrypt(_ plaintext: String) -> String? {
        guard let key = loadOrCreateKey(),
              let data = plaintext.data(using: .utf8) else { return nil }
        do {
            let box = try AES.GCM.seal(data, using: key)
            return box.combined?.base64EncodedString()
        } catch {
            return nil
        }
    }

    /// Decrypts a base64-encoded ciphertext produced by `encrypt(_:)`.
    /// Returns the original string, or `nil` if decryption fails.
    static func decrypt(_ ciphertext: String) -> String? {
        guard let key = loadOrCreateKey(),
              let data = Data(base64Encoded: ciphertext) else { return nil }
        do {
            let box = try AES.GCM.SealedBox(combined: data)
            let plainData = try AES.GCM.open(box, using: key)
            return String(data: plainData, encoding: .utf8)
        } catch {
            return nil
        }
    }

    // MARK: - Key Management

    /// Loads the AES-GCM key from the Keychain, creating and storing it on first use.
    private static func loadOrCreateKey() -> SymmetricKey? {
        if let existing = loadKeyFromKeychain() {
            return existing
        }
        let newKey = SymmetricKey(size: .bits256)
        guard saveKeyToKeychain(newKey) else { return nil }
        return newKey
    }

    private static func loadKeyFromKeychain() -> SymmetricKey? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: keychainService,
            kSecAttrAccount: keychainAccount,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return SymmetricKey(data: data)
    }

    private static func saveKeyToKeychain(_ key: SymmetricKey) -> Bool {
        let keyData = key.withUnsafeBytes { Data($0) }
        let attributes: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: keychainService,
            kSecAttrAccount: keychainAccount,
            kSecValueData: keyData,
            kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let status = SecItemAdd(attributes as CFDictionary, nil)
        return status == errSecSuccess || status == errSecDuplicateItem
    }
}
