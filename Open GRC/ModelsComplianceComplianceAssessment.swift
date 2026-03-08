//
//  ComplianceAssessment.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Évaluation de conformité d'un référentiel
@Model
final class ComplianceAssessment {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var assessmentDescription: String?
    
    // Dates
    var startDate: Date
    var endDate: Date?
    var nextAssessmentDate: Date?
    
    // Résultats globaux (calculés automatiquement)
    var totalRequirements: Int
    var compliantCount: Int
    var partiallyCompliantCount: Int
    var nonCompliantCount: Int
    var notApplicableCount: Int
    var notEvaluatedCount: Int
    
    // Taux de conformité global (0-100)
    var complianceRate: Double
    
    // Relations
    @Relationship
    var framework: Framework?
    
    @Relationship
    var scope: Scope?
    
    @Relationship(inverse: \AssessmentResult.assessment)
    var results: [AssessmentResult]
    
    init(
        id: UUID = UUID(),
        name: String,
        assessmentDescription: String? = nil,
        startDate: Date = Date(),
        endDate: Date? = nil,
        nextAssessmentDate: Date? = nil,
        totalRequirements: Int = 0,
        compliantCount: Int = 0,
        partiallyCompliantCount: Int = 0,
        nonCompliantCount: Int = 0,
        notApplicableCount: Int = 0,
        notEvaluatedCount: Int = 0,
        complianceRate: Double = 0.0,
        framework: Framework? = nil,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.assessmentDescription = assessmentDescription
        self.startDate = startDate
        self.endDate = endDate
        self.nextAssessmentDate = nextAssessmentDate
        self.totalRequirements = totalRequirements
        self.compliantCount = compliantCount
        self.partiallyCompliantCount = partiallyCompliantCount
        self.nonCompliantCount = nonCompliantCount
        self.notApplicableCount = notApplicableCount
        self.notEvaluatedCount = notEvaluatedCount
        self.complianceRate = complianceRate
        self.framework = framework
        self.scope = scope
        
        self.results = []
    }
    
    /// Recalcule le taux de conformité
    func recalculateComplianceRate() {
        let applicable = totalRequirements - notApplicableCount
        guard applicable > 0 else {
            complianceRate = 0
            return
        }
        
        // Formule: (conforme + 0.5 × partiellement conforme) / applicable
        let weighted = Double(compliantCount) + (0.5 * Double(partiallyCompliantCount))
        complianceRate = (weighted / Double(applicable)) * 100
    }
    
    /// Indique si l'évaluation est terminée
    var isCompleted: Bool {
        endDate != nil
    }
    
    /// Indique si une nouvelle évaluation est nécessaire
    var needsReassessment: Bool {
        guard let next = nextAssessmentDate else { return false }
        return Date() > next
    }
}

extension ComplianceAssessment: GRCModel {}

/// Résultat d'évaluation par exigence
@Model
final class AssessmentResult {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Statut
    var complianceStatus: ComplianceStatus
    
    // Notes et preuves
    var notes: String?
    var evidence: String?
    
    // Évaluateur
    var assessedBy: UUID? // User ID
    var assessedDate: Date
    
    // Relations
    @Relationship
    var assessment: ComplianceAssessment?
    
    @Relationship
    var requirement: ComplianceRequirement?
    
    init(
        id: UUID = UUID(),
        complianceStatus: ComplianceStatus,
        notes: String? = nil,
        evidence: String? = nil,
        assessedBy: UUID? = nil,
        assessedDate: Date = Date(),
        assessment: ComplianceAssessment? = nil,
        requirement: ComplianceRequirement? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.complianceStatus = complianceStatus
        self.notes = notes
        self.evidence = evidence
        self.assessedBy = assessedBy
        self.assessedDate = assessedDate
        self.assessment = assessment
        self.requirement = requirement
    }
}

extension AssessmentResult: GRCModel {}
