//
//  EssentialAsset.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type d'actif essentiel
enum EssentialAssetType: String, Codable {
    case process = "process" // Processus métier
    case information = "information" // Actif informationnel
    
    var displayName: String {
        switch self {
        case .process: return "Processus"
        case .information: return "Information"
        }
    }
    
    var icon: String {
        switch self {
        case .process: return "flowchart"
        case .information: return "doc.text"
        }
    }
}

/// Actif essentiel avec valorisation DIC
@Model
final class EssentialAsset {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var assetDescription: String?
    var assetType: EssentialAssetType
    
    // Valorisation DIC (Disponibilité, Intégrité, Confidentialité)
    var confidentiality: DICLevel
    var integrity: DICLevel
    var availability: DICLevel
    
    // Relations
    @Relationship
    var scope: Scope?
    
    @Relationship(inverse: \Activity.essentialAssets)
    var activity: Activity?
    
    @Relationship(inverse: \AssetDependency.essentialAsset)
    var dependencies: [AssetDependency]
    
    @Relationship(inverse: \AssetValuation.essentialAsset)
    var valuations: [AssetValuation]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        assetDescription: String? = nil,
        assetType: EssentialAssetType,
        confidentiality: DICLevel = .none,
        integrity: DICLevel = .none,
        availability: DICLevel = .none,
        scope: Scope? = nil,
        activity: Activity? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.assetDescription = assetDescription
        self.assetType = assetType
        self.confidentiality = confidentiality
        self.integrity = integrity
        self.availability = availability
        self.scope = scope
        self.activity = activity
        
        self.dependencies = []
        self.valuations = []
    }
    
    /// Valeur DIC structurée
    var dicValue: DICValue {
        DICValue(confidentiality: confidentiality, integrity: integrity, availability: availability)
    }
    
    /// Niveau DIC maximum
    var maxDICLevel: DICLevel {
        max(confidentiality, max(integrity, availability))
    }
}

extension EssentialAsset: GRCModel {}
