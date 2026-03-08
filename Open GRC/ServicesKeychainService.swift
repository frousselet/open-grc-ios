//
//  ServicesKeychainService.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import Security

/// Clés pour les éléments stockés en Keychain
enum KeychainKey: String {
    case instanceURL = "instance_url"
    case clientID = "client_id"
    case clientSecret = "client_secret"
    case accessToken = "access_token"
}

/// Wrapper Keychain minimal pour stocker les credentials OAuth de manière sécurisée
enum KeychainService {

    private static let service = Bundle.main.bundleIdentifier ?? "com.rslt.Open-GRC"

    /// Sauvegarde une valeur dans le Keychain
    static func save(_ value: String, for key: KeychainKey) {
        let data = Data(value.utf8)

        // Supprimer l'entrée existante avant d'insérer
        delete(key)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
        ]

        SecItemAdd(query as CFDictionary, nil)
    }

    /// Lit une valeur depuis le Keychain
    static func read(_ key: KeychainKey) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }

        return String(data: data, encoding: .utf8)
    }

    /// Supprime une valeur du Keychain
    static func delete(_ key: KeychainKey) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue,
        ]

        SecItemDelete(query as CFDictionary)
    }

    /// Supprime toutes les valeurs stockées par l'app
    static func deleteAll() {
        for key in [KeychainKey.instanceURL, .clientID, .clientSecret, .accessToken] {
            delete(key)
        }
    }
}
