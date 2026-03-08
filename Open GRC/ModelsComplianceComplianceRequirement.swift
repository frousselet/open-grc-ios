//
//  ComplianceRequirement.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Statut de conformité
enum ComplianceStatus: String, Codable {
    case notEvaluated = "not_evaluated"
    case nonCompliant = "non_compliant"
    case partiallyCompliant = "partially_compliant"
    case compliant = "compliant"
    case notApplicable = "not_applicable"
    
    var displayName: String {
        switch self {
        case .notEvaluated: return "Non évalué"
        case .nonCompliant: return "Non conforme"
        case .partiallyCompliant: return "Partiellement conforme"
        case .compliant: return "Conforme"
        case .notApplicable: return "Non applicable"
        }
    }
    
    var color: String {
        switch self {
        case .notEvaluated: return "gray"
        case .nonCompliant: return "red"
        case .partiallyCompliant: return "orange"
        case .compliant: return "green"
        case .notApplicable: return "blue"
        }
    }
    
    var icon: String {
        switch self {
        case .notEvaluated: return "questionmark.circle"
        case .nonCompliant: return "xmark.circle"
        case .partiallyCompliant: return "exclamationmark.triangle"
        case .compliant: return "checkmark.circle"
        case .notApplicable: return "slash.circle"
        }
    }
}

/// Exigence de conformité par référentiel
@Model
final class ComplianceRequirement {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var requirementDescription: String?
    
    // Ordre
    var order: Int
    
    // Statut de conformité
    var complianceStatus: ComplianceStatus
    
    // Gap analysis
    var gap: String?
    var gapSeverity: ImpactLevel?
    
    // Preuves
    var evidence: String?
    
    // Relations
    @Relationship
    var framework: Framework?
    
    @Relationship
    var section: FrameworkSection?
    
    @Relationship(inverse: \ActionPlan.requirement)
    var actionPlans: [ActionPlan]
    
    @Relationship(inverse: \RequirementMapping.sourceRequirement)
    var mappingsAsSource: [RequirementMapping]
    
    @Relationship(inverse: \RequirementMapping.targetRequirement)
    var mappingsAsTarget: [RequirementMapping]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        requirementDescription: String? = nil,
        order: Int = 0,
        complianceStatus: ComplianceStatus = .notEvaluated,
        gap: String? = nil,
        gapSeverity: ImpactLevel? = nil,
        evidence: String? = nil,
        framework: Framework? = nil,
        section: FrameworkSection? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.requirementDescription = requirementDescription
        self.order = order
        self.complianceStatus = complianceStatus
        self.gap = gap
        self.gapSeverity = gapSeverity
        self.evidence = evidence
        self.framework = framework
        self.section = section
        
        self.actionPlans = []
        self.mappingsAsSource = []
        self.mappingsAsTarget = []
    }
    
    /// Indique si l'exigence a un écart de conformité
    var hasGap: Bool {
        complianceStatus == .nonCompliant || complianceStatus == .partiallyCompliant
    }
}

extension ComplianceRequirement: GRCModel {}
