//
//  AssetDependency.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Dépendance entre actif essentiel et actif de support
@Model
final class AssetDependency {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Relations
    @Relationship
    var essentialAsset: EssentialAsset?
    
    @Relationship
    var supportAsset: SupportAsset?
    
    // Criticité de la dépendance
    var criticality: CriticalityLevel
    
    // Détection SPOF (Single Point of Failure)
    var isSinglePointOfFailure: Bool
    
    // Redondance
    var hasRedundancy: Bool
    var redundancyDescription: String?
    
    init(
        id: UUID = UUID(),
        essentialAsset: EssentialAsset? = nil,
        supportAsset: SupportAsset? = nil,
        criticality: CriticalityLevel = .medium,
        isSinglePointOfFailure: Bool = false,
        hasRedundancy: Bool = false,
        redundancyDescription: String? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.essentialAsset = essentialAsset
        self.supportAsset = supportAsset
        self.criticality = criticality
        self.isSinglePointOfFailure = isSinglePointOfFailure
        self.hasRedundancy = hasRedundancy
        self.redundancyDescription = redundancyDescription
    }
}

extension AssetDependency: GRCModel {}
