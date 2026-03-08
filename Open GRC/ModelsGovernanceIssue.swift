//
//  Issue.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Catégorie PESTLE pour l'analyse d'enjeux
enum PESTLECategory: String, Codable, CaseIterable {
    case political = "political"
    case economic = "economic"
    case social = "social"
    case technological = "technological"
    case legal = "legal"
    case environmental = "environmental"
    
    var displayName: String {
        switch self {
        case .political: return "Politique"
        case .economic: return "Économique"
        case .social: return "Social"
        case .technological: return "Technologique"
        case .legal: return "Légal"
        case .environmental: return "Environnemental"
        }
    }
    
    var icon: String {
        switch self {
        case .political: return "building.columns"
        case .economic: return "chart.line.uptrend.xyaxis"
        case .social: return "person.3"
        case .technological: return "cpu"
        case .legal: return "scale.3d"
        case .environmental: return "leaf"
        }
    }
}

/// Type d'enjeu (interne ou externe)
enum IssueType: String, Codable {
    case `internal` = "internal"
    case external = "external"
}

/// Tendance de l'enjeu
enum IssueTrend: String, Codable {
    case increasing = "increasing"
    case stable = "stable"
    case decreasing = "decreasing"
    
    var displayName: String {
        switch self {
        case .increasing: return "Croissant"
        case .stable: return "Stable"
        case .decreasing: return "Décroissant"
        }
    }
    
    var icon: String {
        switch self {
        case .increasing: return "arrow.up.right"
        case .stable: return "arrow.right"
        case .decreasing: return "arrow.down.right"
        }
    }
}

/// Niveau d'impact
enum ImpactLevel: Int, Codable, Comparable {
    case negligible = 1
    case low = 2
    case medium = 3
    case high = 4
    case critical = 5
    
    static func < (lhs: ImpactLevel, rhs: ImpactLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    var displayName: String {
        switch self {
        case .negligible: return "Négligeable"
        case .low: return "Faible"
        case .medium: return "Moyen"
        case .high: return "Élevé"
        case .critical: return "Critique"
        }
    }
}

/// Enjeu stratégique interne ou externe
@Model
final class Issue {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var issueDescription: String?
    var issueType: IssueType
    var category: PESTLECategory
    
    // Analyse
    var impact: ImpactLevel
    var trend: IssueTrend
    
    // Relations
    @Relationship
    var scope: Scope?
    
    init(
        id: UUID = UUID(),
        name: String,
        issueDescription: String? = nil,
        issueType: IssueType,
        category: PESTLECategory,
        impact: ImpactLevel = .medium,
        trend: IssueTrend = .stable,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.issueDescription = issueDescription
        self.issueType = issueType
        self.category = category
        self.impact = impact
        self.trend = trend
        self.scope = scope
    }
}

extension Issue: GRCModel {}
