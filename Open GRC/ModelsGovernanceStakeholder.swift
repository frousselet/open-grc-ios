//
//  Stakeholder.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type de partie intéressée
enum StakeholderType: String, Codable {
    case `internal` = "internal"
    case external = "external"
}

/// Niveau d'influence
enum InfluenceLevel: Int, Codable, Comparable {
    case low = 1
    case medium = 2
    case high = 3
    
    static func < (lhs: InfluenceLevel, rhs: InfluenceLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    var displayName: String {
        switch self {
        case .low: return "Faible"
        case .medium: return "Moyen"
        case .high: return "Élevé"
        }
    }
}

/// Niveau d'intérêt
enum InterestLevel: Int, Codable, Comparable {
    case low = 1
    case medium = 2
    case high = 3
    
    static func < (lhs: InterestLevel, rhs: InterestLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    var displayName: String {
        switch self {
        case .low: return "Faible"
        case .medium: return "Moyen"
        case .high: return "Élevé"
        }
    }
}

/// Rôle RACI
enum RACIRole: String, Codable {
    case responsible = "R" // Responsible
    case accountable = "A" // Accountable
    case consulted = "C" // Consulted
    case informed = "I" // Informed
    
    var displayName: String {
        switch self {
        case .responsible: return "Responsable (R)"
        case .accountable: return "Approbateur (A)"
        case .consulted: return "Consulté (C)"
        case .informed: return "Informé (I)"
        }
    }
}

/// Partie intéressée avec attentes et niveaux d'influence/intérêt
@Model
final class Stakeholder {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var stakeholderDescription: String?
    var stakeholderType: StakeholderType
    
    // Contact
    var email: String?
    var phone: String?
    var organization: String?
    var position: String?
    
    // Analyse
    var expectations: String?
    var influence: InfluenceLevel
    var interest: InterestLevel
    
    // Relations
    @Relationship
    var scope: Scope?
    
    init(
        id: UUID = UUID(),
        name: String,
        stakeholderDescription: String? = nil,
        stakeholderType: StakeholderType,
        email: String? = nil,
        phone: String? = nil,
        organization: String? = nil,
        position: String? = nil,
        expectations: String? = nil,
        influence: InfluenceLevel = .medium,
        interest: InterestLevel = .medium,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.stakeholderDescription = stakeholderDescription
        self.stakeholderType = stakeholderType
        self.email = email
        self.phone = phone
        self.organization = organization
        self.position = position
        self.expectations = expectations
        self.influence = influence
        self.interest = interest
        self.scope = scope
    }
    
    /// Retourne la matrice de priorité (Influence x Intérêt)
    var priorityScore: Int {
        influence.rawValue * interest.rawValue
    }
}

extension Stakeholder: GRCModel {}
