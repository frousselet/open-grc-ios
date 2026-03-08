//
//  RequirementMapping.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type de relation entre exigences de différents référentiels
enum MappingRelationType: String, Codable {
    case equivalent = "equivalent" // Équivalent
    case partial = "partial" // Partiellement équivalent
    case includes = "includes" // Inclut
    case related = "related" // Lié
    
    var displayName: String {
        switch self {
        case .equivalent: return "Équivalent"
        case .partial: return "Partiellement équivalent"
        case .includes: return "Inclut"
        case .related: return "Lié"
        }
    }
    
    var icon: String {
        switch self {
        case .equivalent: return "equal.circle"
        case .partial: return "divide.circle"
        case .includes: return "circle.inset.filled"
        case .related: return "link.circle"
        }
    }
}

/// Mapping entre exigences de différents référentiels
@Model
final class RequirementMapping {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Type de relation
    var relationType: MappingRelationType
    
    // Commentaire
    var mappingDescription: String?
    
    // Relations
    @Relationship
    var sourceRequirement: ComplianceRequirement?
    
    @Relationship
    var targetRequirement: ComplianceRequirement?
    
    init(
        id: UUID = UUID(),
        relationType: MappingRelationType,
        mappingDescription: String? = nil,
        sourceRequirement: ComplianceRequirement? = nil,
        targetRequirement: ComplianceRequirement? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.relationType = relationType
        self.mappingDescription = mappingDescription
        self.sourceRequirement = sourceRequirement
        self.targetRequirement = targetRequirement
    }
}

extension RequirementMapping: GRCModel {}
