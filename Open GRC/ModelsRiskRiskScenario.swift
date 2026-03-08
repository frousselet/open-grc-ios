//
//  RiskScenario.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Scénario de risque ISO 27005 (menace x vulnérabilité)
@Model
final class RiskScenario {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var scenarioDescription: String?
    
    // Évaluation combinée (menace x vulnérabilité)
    var combinedLikelihood: Int // 1-5
    var combinedImpact: Int // 1-5
    
    // Relations
    @Relationship
    var risk: Risk?
    
    @Relationship
    var threat: Threat?
    
    @Relationship
    var vulnerability: Vulnerability?
    
    @Relationship
    var essentialAsset: EssentialAsset?
    
    init(
        id: UUID = UUID(),
        name: String,
        scenarioDescription: String? = nil,
        combinedLikelihood: Int = 3,
        combinedImpact: Int = 3,
        risk: Risk? = nil,
        threat: Threat? = nil,
        vulnerability: Vulnerability? = nil,
        essentialAsset: EssentialAsset? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.scenarioDescription = scenarioDescription
        self.combinedLikelihood = max(1, min(5, combinedLikelihood))
        self.combinedImpact = max(1, min(5, combinedImpact))
        self.risk = risk
        self.threat = threat
        self.vulnerability = vulnerability
        self.essentialAsset = essentialAsset
    }
    
    /// Évaluation du scénario
    var assessment: RiskAssessment {
        RiskAssessment(likelihood: combinedLikelihood, impact: combinedImpact)
    }
    
    /// Niveau de risque du scénario
    var level: RiskLevel {
        assessment.level
    }
}

extension RiskScenario: GRCModel {}
