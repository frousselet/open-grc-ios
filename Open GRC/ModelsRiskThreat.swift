//
//  Threat.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type de menace
enum ThreatType: String, Codable {
    case deliberate = "deliberate" // Délibérée
    case accidental = "accidental" // Accidentelle
    case environmental = "environmental" // Environnementale
    
    var displayName: String {
        switch self {
        case .deliberate: return "Délibérée"
        case .accidental: return "Accidentelle"
        case .environmental: return "Environnementale"
        }
    }
    
    var icon: String {
        switch self {
        case .deliberate: return "person.fill.xmark"
        case .accidental: return "exclamationmark.triangle"
        case .environmental: return "cloud.bolt"
        }
    }
}

/// Origine de la menace
enum ThreatOrigin: String, Codable {
    case external = "external"
    case `internal` = "internal"
    
    var displayName: String {
        switch self {
        case .external: return "Externe"
        case .`internal`: return "Interne"
        }
    }
}

/// Catalogue de menaces réutilisables
@Model
final class Threat {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var threatDescription: String?
    
    // Classification
    var threatType: ThreatType
    var origin: ThreatOrigin
    
    // Relations
    @Relationship(inverse: \RiskScenario.threat)
    var scenarios: [RiskScenario]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        threatDescription: String? = nil,
        threatType: ThreatType,
        origin: ThreatOrigin
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.threatDescription = threatDescription
        self.threatType = threatType
        self.origin = origin
        
        self.scenarios = []
    }
}

extension Threat: GRCModel {}
