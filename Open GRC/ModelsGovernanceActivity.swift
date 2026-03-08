//
//  Activity.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type d'activité
enum ActivityType: String, Codable {
    case core = "core" // Activité cœur de métier
    case support = "support" // Activité de support
    case management = "management" // Activité de management
    
    var displayName: String {
        switch self {
        case .core: return "Cœur de métier"
        case .support: return "Support"
        case .management: return "Management"
        }
    }
    
    var icon: String {
        switch self {
        case .core: return "star.fill"
        case .support: return "wrench.and.screwdriver"
        case .management: return "person.3"
        }
    }
}

/// Niveau de criticité
enum CriticalityLevel: Int, Codable, Comparable {
    case low = 1
    case medium = 2
    case high = 3
    case critical = 4
    
    static func < (lhs: CriticalityLevel, rhs: CriticalityLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    var displayName: String {
        switch self {
        case .low: return "Faible"
        case .medium: return "Moyen"
        case .high: return "Élevé"
        case .critical: return "Critique"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "yellow"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
}

/// Activité métier hiérarchique (processus)
@Model
final class Activity {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var activityDescription: String?
    var activityType: ActivityType
    
    // Criticité
    var criticality: CriticalityLevel
    
    // Hiérarchie
    var parent: Activity?

    @Relationship(deleteRule: .nullify)
    var children: [Activity]

    // Actifs essentiels rattachés
    var essentialAssets: [EssentialAsset]

    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        activityDescription: String? = nil,
        activityType: ActivityType,
        criticality: CriticalityLevel = .medium,
        parent: Activity? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.activityDescription = activityDescription
        self.activityType = activityType
        self.criticality = criticality
        self.parent = parent
        
        self.children = []
        self.essentialAssets = []
    }
    
    /// Chemin complet dans la hiérarchie
    var fullPath: String {
        var path = [name]
        var current = parent
        while let parentActivity = current {
            path.insert(parentActivity.name, at: 0)
            current = parentActivity.parent
        }
        return path.joined(separator: " > ")
    }
    
    /// Niveau de profondeur dans la hiérarchie
    var depth: Int {
        var level = 0
        var current = parent
        while current != nil {
            level += 1
            current = current?.parent
        }
        return level
    }
}

extension Activity: GRCModel {}
