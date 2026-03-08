//
//  BaseModel.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Protocol de base pour tous les modèles GRC avec versioning et audit
protocol GRCModel {
    var id: UUID { get }
    var version: Int { get set }
    var createdAt: Date { get }
    var updatedAt: Date { get set }
    var isActive: Bool { get set }
}

/// Énumération pour les statuts d'approbation
enum ApprovalStatus: String, Codable {
    case draft = "draft"
    case submitted = "submitted"
    case approved = "approved"
    case rejected = "rejected"
}

/// Énumération pour les niveaux DIC (Disponibilité, Intégrité, Confidentialité)
enum DICLevel: Int, Codable, Comparable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3
    case critical = 4
    
    static func < (lhs: DICLevel, rhs: DICLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    var displayName: String {
        switch self {
        case .none: return "Aucun"
        case .low: return "Faible"
        case .medium: return "Moyen"
        case .high: return "Élevé"
        case .critical: return "Critique"
        }
    }
    
    var color: String {
        switch self {
        case .none: return "gray"
        case .low: return "green"
        case .medium: return "yellow"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
}

/// Structure pour les valeurs DIC
struct DICValue: Codable, Hashable {
    var confidentiality: DICLevel
    var integrity: DICLevel
    var availability: DICLevel
    
    init(confidentiality: DICLevel = .none, integrity: DICLevel = .none, availability: DICLevel = .none) {
        self.confidentiality = confidentiality
        self.integrity = integrity
        self.availability = availability
    }
    
    /// Retourne le niveau maximum parmi les trois dimensions
    var maxLevel: DICLevel {
        max(confidentiality, max(integrity, availability))
    }
}
