//
//  FrameworkSection.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Section hiérarchique d'un référentiel
@Model
final class FrameworkSection {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var sectionDescription: String?
    
    // Ordre
    var order: Int
    
    // Hiérarchie
    @Relationship(inverse: \FrameworkSection.children)
    var parent: FrameworkSection?
    
    @Relationship
    var children: [FrameworkSection]
    
    // Relations
    @Relationship
    var framework: Framework?
    
    @Relationship(inverse: \ComplianceRequirement.section)
    var requirements: [ComplianceRequirement]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        sectionDescription: String? = nil,
        order: Int = 0,
        parent: FrameworkSection? = nil,
        framework: Framework? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.sectionDescription = sectionDescription
        self.order = order
        self.parent = parent
        self.framework = framework
        
        self.children = []
        self.requirements = []
    }
    
    /// Chemin complet dans la hiérarchie
    var fullPath: String {
        var path = [name]
        var current = parent
        while let parentSection = current {
            path.insert(parentSection.name, at: 0)
            current = parentSection.parent
        }
        return path.joined(separator: " > ")
    }
    
    /// Niveau de profondeur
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

extension FrameworkSection: GRCModel {}
