//
//  Models.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//
//  Ce fichier regroupe tous les imports de modèles pour faciliter l'utilisation
//

import Foundation
import SwiftData

// MARK: - Base Types

// BaseModel.swift exporte :
// - protocol GRCModel
// - enum ApprovalStatus
// - enum DICLevel
// - struct DICValue

// MARK: - Governance Models

// Scope.swift
// Site.swift
// Issue.swift (avec PESTLECategory, IssueType, IssueTrend, ImpactLevel)
// Stakeholder.swift (avec StakeholderType, InfluenceLevel, InterestLevel, RACIRole)
// Objective.swift (avec ObjectiveType)
// Activity.swift (avec ActivityType, CriticalityLevel)

// MARK: - Asset Models

// EssentialAsset.swift (avec EssentialAssetType)
// SupportAsset.swift (avec SupportAssetType, LifecycleStatus)
// AssetDependency.swift
// AssetGroup.swift
// AssetValuation.swift

// MARK: - Risk Models

// Risk.swift (avec RiskTreatment, RiskLevel, RiskAssessment)
// Threat.swift (avec ThreatType, ThreatOrigin)
// Vulnerability.swift (avec VulnerabilitySeverity)
// RiskScenario.swift
// TreatmentPlan.swift (avec TreatmentPlanStatus, ActionPriority)
// RiskAcceptance.swift

// MARK: - Compliance Models

// Framework.swift (avec FrameworkType, FrameworkCategory)
// FrameworkSection.swift
// ComplianceRequirement.swift (avec ComplianceStatus)
// ComplianceAssessment.swift + AssessmentResult
// ActionPlan.swift
// RequirementMapping.swift (avec MappingRelationType)

/// Helper pour créer un ModelContainer de test avec tous les modèles
func createTestModelContainer() throws -> ModelContainer {
    let schema = Schema([
        // Governance
        Scope.self,
        Site.self,
        Issue.self,
        Stakeholder.self,
        Objective.self,
        Activity.self,
        
        // Assets
        EssentialAsset.self,
        SupportAsset.self,
        AssetDependency.self,
        AssetGroup.self,
        AssetValuation.self,
        
        // Risk
        Risk.self,
        Threat.self,
        Vulnerability.self,
        RiskScenario.self,
        TreatmentPlan.self,
        TreatmentAction.self,
        RiskAcceptance.self,
        
        // Compliance
        Framework.self,
        FrameworkSection.self,
        ComplianceRequirement.self,
        ComplianceAssessment.self,
        AssessmentResult.self,
        ActionPlan.self,
        RequirementMapping.self,
    ])
    
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    return try ModelContainer(for: schema, configurations: [configuration])
}

/// Helper pour créer des données de test
@MainActor
func createSampleData(in context: ModelContext) {
    // Créer un périmètre de test
    let scope = Scope(
        name: "Entreprise",
        code: "ENT-001",
        scopeDescription: "Périmètre principal de l'entreprise"
    )
    context.insert(scope)
    
    // Créer un site de test
    let site = Site(
        name: "Siège social",
        code: "SITE-HQ",
        siteType: .physical,
        address: "123 Rue de la Technologie",
        city: "Paris",
        country: "France",
        scope: scope
    )
    context.insert(site)
    
    // Créer un objectif de test
    let objective = Objective(
        name: "Améliorer la conformité ISO 27001",
        objectiveType: .security,
        kpiName: "Taux de conformité",
        kpiUnit: "%",
        targetValue: 100,
        currentValue: 75,
        scope: scope
    )
    context.insert(objective)
    
    // Créer un risque de test
    let risk = Risk(
        name: "Perte de données sensibles",
        code: "RISK-001",
        riskDescription: "Risque de fuite de données clients",
        initialLikelihood: 4,
        initialImpact: 5,
        currentLikelihood: 3,
        currentImpact: 4,
        residualLikelihood: 2,
        residualImpact: 3,
        treatment: .mitigate,
        scope: scope
    )
    context.insert(risk)
    
    // Créer un référentiel de test
    let framework = Framework(
        name: "ISO/IEC 27001:2022",
        code: "ISO27001",
        frameworkType: .standard,
        category: .security,
        jurisdiction: "Global",
        frameworkVersion: "2022",
        scope: scope
    )
    context.insert(framework)
    
    // Créer un actif essentiel de test
    let essentialAsset = EssentialAsset(
        name: "Base de données clients",
        code: "EA-001",
        assetType: .information,
        confidentiality: .critical,
        integrity: .high,
        availability: .high,
        scope: scope
    )
    context.insert(essentialAsset)
    
    // Créer un actif de support de test
    let supportAsset = SupportAsset(
        name: "Serveur de production",
        code: "SA-001",
        assetType: .hardware,
        lifecycleStatus: .active,
        manufacturer: "Dell",
        model: "PowerEdge R740",
        scope: scope,
        site: site
    )
    context.insert(supportAsset)
    
    // Sauvegarder
    try? context.save()
}
