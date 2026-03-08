//
//  Framework.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type de référentiel
enum FrameworkType: String, Codable {
    case standard = "standard" // Norme (ISO, NIST, etc.)
    case regulation = "regulation" // Réglementation
    case policy = "policy" // Politique interne
    
    var displayName: String {
        switch self {
        case .standard: return "Norme"
        case .regulation: return "Réglementation"
        case .policy: return "Politique"
        }
    }
    
    var icon: String {
        switch self {
        case .standard: return "doc.text.magnifyingglass"
        case .regulation: return "scale.3d"
        case .policy: return "doc.plaintext"
        }
    }
}

/// Catégorie de référentiel
enum FrameworkCategory: String, Codable {
    case security = "security"
    case privacy = "privacy"
    case quality = "quality"
    case environmental = "environmental"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .security: return "Sécurité"
        case .privacy: return "Confidentialité"
        case .quality: return "Qualité"
        case .environmental: return "Environnement"
        case .other: return "Autre"
        }
    }
    
    var icon: String {
        switch self {
        case .security: return "lock.shield"
        case .privacy: return "hand.raised"
        case .quality: return "checkmark.seal"
        case .environmental: return "leaf"
        case .other: return "folder"
        }
    }
}

/// Référentiel de conformité (ISO 27001, GDPR, NIS2, etc.)
@Model
final class Framework {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var frameworkDescription: String?
    
    // Classification
    var frameworkType: FrameworkType
    var category: FrameworkCategory
    
    // Juridiction
    var jurisdiction: String? // ex: "EU", "FR", "Global"
    
    // Version du référentiel
    var frameworkVersion: String?
    var effectiveDate: Date?
    
    // Relations
    @Relationship
    var scope: Scope?
    
    @Relationship(inverse: \FrameworkSection.framework)
    var sections: [FrameworkSection]
    
    @Relationship(inverse: \ComplianceRequirement.framework)
    var requirements: [ComplianceRequirement]
    
    @Relationship(inverse: \ComplianceAssessment.framework)
    var assessments: [ComplianceAssessment]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        frameworkDescription: String? = nil,
        frameworkType: FrameworkType,
        category: FrameworkCategory,
        jurisdiction: String? = nil,
        frameworkVersion: String? = nil,
        effectiveDate: Date? = nil,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.frameworkDescription = frameworkDescription
        self.frameworkType = frameworkType
        self.category = category
        self.jurisdiction = jurisdiction
        self.frameworkVersion = frameworkVersion
        self.effectiveDate = effectiveDate
        self.scope = scope
        
        self.sections = []
        self.requirements = []
        self.assessments = []
    }
}

extension Framework: GRCModel {}
