//
//  ModelsAuthUser.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation

/// Utilisateur authentifié — réponse de GET /api/v1/auth/me/
struct AuthUser: Codable, Identifiable, Equatable {
    let id: String
    let email: String
    let firstName: String
    let lastName: String
    let jobTitle: String?

    /// Nom complet de l'utilisateur
    var displayName: String {
        let full = "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
        return full.isEmpty ? email : full
    }

    /// Initiales pour l'avatar (max 2 caractères)
    var initials: String {
        let first = firstName.first.map(String.init) ?? ""
        let last = lastName.first.map(String.init) ?? ""
        let result = "\(first)\(last)".uppercased()
        return result.isEmpty ? String(email.prefix(1)).uppercased() : result
    }
}
