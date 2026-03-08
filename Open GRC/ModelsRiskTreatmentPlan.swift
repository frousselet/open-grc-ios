//
//  TreatmentPlan.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Statut d'un plan de traitement
enum TreatmentPlanStatus: String, Codable {
    case planned = "planned"
    case inProgress = "in_progress"
    case completed = "completed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .planned: return "Planifié"
        case .inProgress: return "En cours"
        case .completed: return "Terminé"
        case .cancelled: return "Annulé"
        }
    }
    
    var color: String {
        switch self {
        case .planned: return "blue"
        case .inProgress: return "orange"
        case .completed: return "green"
        case .cancelled: return "gray"
        }
    }
}

/// Priorité d'une action
enum ActionPriority: Int, Codable, Comparable {
    case low = 1
    case medium = 2
    case high = 3
    case critical = 4
    
    static func < (lhs: ActionPriority, rhs: ActionPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    var displayName: String {
        switch self {
        case .low: return "Faible"
        case .medium: return "Moyenne"
        case .high: return "Élevée"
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

/// Plan de traitement du risque avec actions ordonnées
@Model
final class TreatmentPlan {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var planDescription: String?
    
    // Statut et progression
    var status: TreatmentPlanStatus
    var progress: Int // 0-100
    
    // Coûts
    var estimatedCost: Decimal?
    var actualCost: Decimal?
    
    // Dates
    var startDate: Date?
    var targetDate: Date?
    var completedDate: Date?
    
    // Relations
    @Relationship
    var risk: Risk?
    
    @Relationship(inverse: \TreatmentAction.plan)
    var actions: [TreatmentAction]
    
    init(
        id: UUID = UUID(),
        name: String,
        planDescription: String? = nil,
        status: TreatmentPlanStatus = .planned,
        progress: Int = 0,
        estimatedCost: Decimal? = nil,
        actualCost: Decimal? = nil,
        startDate: Date? = nil,
        targetDate: Date? = nil,
        completedDate: Date? = nil,
        risk: Risk? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.planDescription = planDescription
        self.status = status
        self.progress = max(0, min(100, progress))
        self.estimatedCost = estimatedCost
        self.actualCost = actualCost
        self.startDate = startDate
        self.targetDate = targetDate
        self.completedDate = completedDate
        self.risk = risk
        
        self.actions = []
    }
    
    /// Indique si le plan est en retard
    var isOverdue: Bool {
        guard let target = targetDate, status != .completed else {
            return false
        }
        return Date() > target
    }
    
    /// Calcule la progression moyenne des actions
    var calculatedProgress: Int {
        guard !actions.isEmpty else { return 0 }
        let total = actions.reduce(0) { $0 + $1.progress }
        return total / actions.count
    }
}

extension TreatmentPlan: GRCModel {}

/// Action de traitement dans un plan
@Model
final class TreatmentAction {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var actionDescription: String?
    
    // Ordre dans le plan
    var order: Int
    
    // Priorité
    var priority: ActionPriority
    
    // Progression
    var progress: Int // 0-100
    
    // Responsable
    var assignedTo: UUID? // User ID
    
    // Dates
    var dueDate: Date?
    var completedDate: Date?
    
    // Relations
    @Relationship
    var plan: TreatmentPlan?
    
    init(
        id: UUID = UUID(),
        name: String,
        actionDescription: String? = nil,
        order: Int = 0,
        priority: ActionPriority = .medium,
        progress: Int = 0,
        assignedTo: UUID? = nil,
        dueDate: Date? = nil,
        completedDate: Date? = nil,
        plan: TreatmentPlan? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.actionDescription = actionDescription
        self.order = order
        self.priority = priority
        self.progress = max(0, min(100, progress))
        self.assignedTo = assignedTo
        self.dueDate = dueDate
        self.completedDate = completedDate
        self.plan = plan
    }
    
    /// Indique si l'action est terminée
    var isCompleted: Bool {
        progress >= 100 || completedDate != nil
    }
    
    /// Indique si l'action est en retard
    var isOverdue: Bool {
        guard let due = dueDate, !isCompleted else {
            return false
        }
        return Date() > due
    }
}

extension TreatmentAction: GRCModel {}
