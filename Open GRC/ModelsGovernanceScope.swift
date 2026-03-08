//
//  Scope.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Périmètre organisationnel hiérarchique avec versioning et workflow d'approbation
@Model
final class Scope {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var scopeDescription: String?
    
    // Workflow d'approbation
    var approvalStatus: ApprovalStatus
    var submittedAt: Date?
    var approvedAt: Date?
    var submittedBy: UUID? // User ID
    var approvedBy: UUID? // User ID
    
    // Hiérarchie
    @Relationship(inverse: \Scope.children)
    var parent: Scope?
    
    @Relationship
    var children: [Scope]
    
    // Relations
    @Relationship(inverse: \Site.scope)
    var sites: [Site]
    
    @Relationship(inverse: \Issue.scope)
    var issues: [Issue]
    
    @Relationship(inverse: \Stakeholder.scope)
    var stakeholders: [Stakeholder]
    
    @Relationship(inverse: \Objective.scope)
    var objectives: [Objective]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        scopeDescription: String? = nil,
        parent: Scope? = nil,
        approvalStatus: ApprovalStatus = .draft
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.scopeDescription = scopeDescription
        self.parent = parent
        self.approvalStatus = approvalStatus
        
        self.children = []
        self.sites = []
        self.issues = []
        self.stakeholders = []
        self.objectives = []
    }
    
    /// Chemin complet dans la hiérarchie (ex: "Groupe > Division > Service")
    var fullPath: String {
        var path = [name]
        var current = parent
        while let parentScope = current {
            path.insert(parentScope.name, at: 0)
            current = parentScope.parent
        }
        return path.joined(separator: " > ")
    }
    
    /// Niveau de profondeur dans la hiérarchie (0 = racine)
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

extension Scope: GRCModel {}
