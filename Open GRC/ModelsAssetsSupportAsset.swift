//
//  SupportAsset.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type d'actif de support
enum SupportAssetType: String, Codable {
    case hardware = "hardware"
    case software = "software"
    case network = "network"
    case service = "service"
    case site = "site"
    case people = "people"
    
    var displayName: String {
        switch self {
        case .hardware: return "Matériel"
        case .software: return "Logiciel"
        case .network: return "Réseau"
        case .service: return "Service"
        case .site: return "Site"
        case .people: return "Personnel"
        }
    }
    
    var icon: String {
        switch self {
        case .hardware: return "desktopcomputer"
        case .software: return "app"
        case .network: return "network"
        case .service: return "cloud"
        case .site: return "building.2"
        case .people: return "person"
        }
    }
}

/// Statut du cycle de vie
enum LifecycleStatus: String, Codable {
    case active = "active"
    case deprecated = "deprecated"
    case endOfLife = "end_of_life"
    case retired = "retired"
    
    var displayName: String {
        switch self {
        case .active: return "Actif"
        case .deprecated: return "Déprécié"
        case .endOfLife: return "Fin de vie"
        case .retired: return "Retiré"
        }
    }
    
    var color: String {
        switch self {
        case .active: return "green"
        case .deprecated: return "orange"
        case .endOfLife: return "red"
        case .retired: return "gray"
        }
    }
}

/// Actif de support (infrastructure IT) avec gestion du cycle de vie
@Model
final class SupportAsset {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var assetDescription: String?
    var assetType: SupportAssetType
    
    // Cycle de vie
    var lifecycleStatus: LifecycleStatus
    var purchaseDate: Date?
    var endOfLifeDate: Date?
    var warrantyEndDate: Date?
    
    // Technique
    var manufacturer: String?
    var model: String?
    var serialNumber: String?
    var productVersion: String? // Version du produit (ex: "2.1.3")
    
    // Valorisation DIC héritée (calculée depuis les actifs essentiels liés)
    var inheritedConfidentiality: DICLevel
    var inheritedIntegrity: DICLevel
    var inheritedAvailability: DICLevel
    
    // Relations
    @Relationship
    var scope: Scope?
    
    @Relationship
    var site: Site?
    
    @Relationship
    var assetGroup: AssetGroup?
    
    @Relationship(inverse: \AssetDependency.supportAsset)
    var dependencies: [AssetDependency]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        assetDescription: String? = nil,
        assetType: SupportAssetType,
        lifecycleStatus: LifecycleStatus = .active,
        purchaseDate: Date? = nil,
        endOfLifeDate: Date? = nil,
        warrantyEndDate: Date? = nil,
        manufacturer: String? = nil,
        model: String? = nil,
        serialNumber: String? = nil,
        productVersion: String? = nil,
        scope: Scope? = nil,
        site: Site? = nil,
        assetGroup: AssetGroup? = nil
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
        self.lifecycleStatus = lifecycleStatus
        self.purchaseDate = purchaseDate
        self.endOfLifeDate = endOfLifeDate
        self.warrantyEndDate = warrantyEndDate
        self.manufacturer = manufacturer
        self.model = model
        self.serialNumber = serialNumber
        self.productVersion = productVersion
        self.scope = scope
        self.site = site
        self.assetGroup = assetGroup
        
        // Valeurs DIC héritées initialisées à "none"
        self.inheritedConfidentiality = .none
        self.inheritedIntegrity = .none
        self.inheritedAvailability = .none
        
        self.dependencies = []
    }
    
    /// Valeur DIC héritée structurée
    var inheritedDICValue: DICValue {
        DICValue(
            confidentiality: inheritedConfidentiality,
            integrity: inheritedIntegrity,
            availability: inheritedAvailability
        )
    }
    
    /// Indique si l'actif est en fin de vie
    var isEndOfLife: Bool {
        guard let eolDate = endOfLifeDate else { return false }
        return Date() >= eolDate
    }
    
    /// Indique si la garantie est expirée
    var isWarrantyExpired: Bool {
        guard let warrantyDate = warrantyEndDate else { return false }
        return Date() >= warrantyDate
    }
    
    /// Indique si l'actif nécessite une attention (EOL proche ou garantie expirée)
    var needsAttention: Bool {
        isEndOfLife || isWarrantyExpired || lifecycleStatus == .endOfLife
    }
}

extension SupportAsset: GRCModel {}
