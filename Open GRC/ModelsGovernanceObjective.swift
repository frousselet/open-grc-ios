//
//  Objective.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type d'objectif
enum ObjectiveType: String, Codable {
    case security = "security"
    case business = "business"
    
    var displayName: String {
        switch self {
        case .security: return "Sécurité"
        case .business: return "Business"
        }
    }
    
    var icon: String {
        switch self {
        case .security: return "shield"
        case .business: return "chart.bar"
        }
    }
}

/// Objectif avec suivi KPI
@Model
final class Objective {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var objectiveDescription: String?
    var objectiveType: ObjectiveType
    
    // KPI
    var kpiName: String?
    var kpiUnit: String? // ex: "%", "€", "jours"
    var targetValue: Double?
    var currentValue: Double?
    
    // Dates
    var startDate: Date?
    var targetDate: Date?
    
    // Relations
    @Relationship
    var scope: Scope?
    
    init(
        id: UUID = UUID(),
        name: String,
        objectiveDescription: String? = nil,
        objectiveType: ObjectiveType,
        kpiName: String? = nil,
        kpiUnit: String? = nil,
        targetValue: Double? = nil,
        currentValue: Double? = nil,
        startDate: Date? = nil,
        targetDate: Date? = nil,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.objectiveDescription = objectiveDescription
        self.objectiveType = objectiveType
        self.kpiName = kpiName
        self.kpiUnit = kpiUnit
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.startDate = startDate
        self.targetDate = targetDate
        self.scope = scope
    }
    
    /// Calcule le pourcentage de progression (0-100)
    var progressPercentage: Double {
        guard let target = targetValue, let current = currentValue, target > 0 else {
            return 0
        }
        return min(100, max(0, (current / target) * 100))
    }
    
    /// Indique si l'objectif est atteint
    var isAchieved: Bool {
        guard let target = targetValue, let current = currentValue else {
            return false
        }
        return current >= target
    }
    
    /// Indique si l'objectif est en retard
    var isOverdue: Bool {
        guard let target = targetDate else {
            return false
        }
        return Date() > target && !isAchieved
    }
}

extension Objective: GRCModel {}
