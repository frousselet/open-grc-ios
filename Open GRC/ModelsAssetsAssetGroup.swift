//
//  AssetGroup.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Groupe logique d'actifs de support
@Model
final class AssetGroup {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var groupDescription: String?
    
    // Relations
    @Relationship
    var scope: Scope?
    
    @Relationship(inverse: \SupportAsset.assetGroup)
    var assets: [SupportAsset]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        groupDescription: String? = nil,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.groupDescription = groupDescription
        self.scope = scope
        
        self.assets = []
    }
    
    /// Nombre d'actifs dans le groupe
    var assetCount: Int {
        assets.count
    }
}

extension AssetGroup: GRCModel {}
