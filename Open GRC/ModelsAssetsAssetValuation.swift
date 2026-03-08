//
//  AssetValuation.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Historique de valorisation DIC d'un actif essentiel
@Model
final class AssetValuation {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Relations
    @Relationship
    var essentialAsset: EssentialAsset?
    
    // Valorisation historique
    var valuationDate: Date
    var confidentiality: DICLevel
    var integrity: DICLevel
    var availability: DICLevel
    
    // Justification
    var justification: String?
    var valuatedBy: UUID? // User ID
    
    init(
        id: UUID = UUID(),
        essentialAsset: EssentialAsset? = nil,
        valuationDate: Date = Date(),
        confidentiality: DICLevel,
        integrity: DICLevel,
        availability: DICLevel,
        justification: String? = nil,
        valuatedBy: UUID? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.essentialAsset = essentialAsset
        self.valuationDate = valuationDate
        self.confidentiality = confidentiality
        self.integrity = integrity
        self.availability = availability
        self.justification = justification
        self.valuatedBy = valuatedBy
    }
    
    /// Valeur DIC structurée
    var dicValue: DICValue {
        DICValue(confidentiality: confidentiality, integrity: integrity, availability: availability)
    }
}

extension AssetValuation: GRCModel {}
