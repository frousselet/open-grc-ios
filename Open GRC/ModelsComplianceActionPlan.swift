//
//  ActionPlan.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Plan d'action pour combler les écarts de conformité
@Model
final class ActionPlan {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var actionDescription: String?
    
    // Priorité et statut
    var priority: ActionPriority
    var status: TreatmentPlanStatus
    var progress: Int // 0-100
    
    // Coûts
    var estimatedCost: Decimal?
    var actualCost: Decimal?
    
    // Dates
    var startDate: Date?
    var dueDate: Date?
    var completedDate: Date?
    
    // Responsable
    var assignedTo: UUID? // User ID
    
    // Relations
    @Relationship
    var requirement: ComplianceRequirement?
    
    @Relationship
    var scope: Scope?
    
    init(
        id: UUID = UUID(),
        name: String,
        actionDescription: String? = nil,
        priority: ActionPriority = .medium,
        status: TreatmentPlanStatus = .planned,
        progress: Int = 0,
        estimatedCost: Decimal? = nil,
        actualCost: Decimal? = nil,
        startDate: Date? = nil,
        dueDate: Date? = nil,
        completedDate: Date? = nil,
        assignedTo: UUID? = nil,
        requirement: ComplianceRequirement? = nil,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.actionDescription = actionDescription
        self.priority = priority
        self.status = status
        self.progress = max(0, min(100, progress))
        self.estimatedCost = estimatedCost
        self.actualCost = actualCost
        self.startDate = startDate
        self.dueDate = dueDate
        self.completedDate = completedDate
        self.assignedTo = assignedTo
        self.requirement = requirement
        self.scope = scope
    }
    
    /// Indique si l'action est terminée
    var isCompleted: Bool {
        status == .completed || completedDate != nil
    }
    
    /// Indique si l'action est en retard
    var isOverdue: Bool {
        guard let due = dueDate, !isCompleted else {
            return false
        }
        return Date() > due
    }
}

extension ActionPlan: GRCModel {}
