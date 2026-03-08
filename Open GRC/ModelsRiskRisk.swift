//
//  Risk.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Décision de traitement du risque
enum RiskTreatment: String, Codable {
    case accept = "accept" // Accepter
    case mitigate = "mitigate" // Réduire
    case transfer = "transfer" // Transférer
    case avoid = "avoid" // Éviter
    
    var displayName: String {
        switch self {
        case .accept: return "Accepter"
        case .mitigate: return "Réduire"
        case .transfer: return "Transférer"
        case .avoid: return "Éviter"
        }
    }
    
    var icon: String {
        switch self {
        case .accept: return "checkmark.circle"
        case .mitigate: return "shield.lefthalf.filled"
        case .transfer: return "arrow.right.circle"
        case .avoid: return "xmark.circle"
        }
    }
}

/// Niveau de risque calculé
enum RiskLevel: String, Codable, Comparable {
    case negligible = "negligible"
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
    
    static func < (lhs: RiskLevel, rhs: RiskLevel) -> Bool {
        let order: [RiskLevel] = [.negligible, .low, .medium, .high, .critical]
        guard let lhsIndex = order.firstIndex(of: lhs),
              let rhsIndex = order.firstIndex(of: rhs) else {
            return false
        }
        return lhsIndex < rhsIndex
    }
    
    var displayName: String {
        switch self {
        case .negligible: return "Négligeable"
        case .low: return "Faible"
        case .medium: return "Moyen"
        case .high: return "Élevé"
        case .critical: return "Critique"
        }
    }
    
    var color: String {
        switch self {
        case .negligible: return "green"
        case .low: return "blue"
        case .medium: return "yellow"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
}

/// Structure pour une évaluation de risque (vraisemblance x impact)
struct RiskAssessment: Codable, Hashable {
    var likelihood: Int // 1-5
    var impact: Int // 1-5
    
    init(likelihood: Int = 1, impact: Int = 1) {
        self.likelihood = max(1, min(5, likelihood))
        self.impact = max(1, min(5, impact))
    }
    
    /// Score de risque brut (likelihood x impact)
    var score: Int {
        likelihood * impact
    }
    
    /// Niveau de risque calculé selon le score
    var level: RiskLevel {
        switch score {
        case 1...4: return .negligible
        case 5...9: return .low
        case 10...15: return .medium
        case 16...20: return .high
        case 21...25: return .critical
        default: return .negligible
        }
    }
}

/// Risque avec évaluation à trois niveaux (initial, actuel, résiduel)
@Model
final class Risk {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var riskDescription: String?
    
    // Évaluations à trois niveaux
    var initialLikelihood: Int // Vraisemblance initiale (1-5)
    var initialImpact: Int // Impact initial (1-5)
    
    var currentLikelihood: Int // Vraisemblance actuelle (1-5)
    var currentImpact: Int // Impact actuel (1-5)
    
    var residualLikelihood: Int // Vraisemblance résiduelle (1-5)
    var residualImpact: Int // Impact résiduel (1-5)
    
    // Traitement
    var treatment: RiskTreatment
    var treatmentDescription: String?
    
    // Dates
    var identifiedDate: Date
    var reviewDate: Date?
    
    // Relations
    @Relationship
    var scope: Scope?
    
    @Relationship(inverse: \RiskScenario.risk)
    var scenarios: [RiskScenario]
    
    @Relationship(inverse: \TreatmentPlan.risk)
    var treatmentPlans: [TreatmentPlan]
    
    @Relationship(inverse: \RiskAcceptance.risk)
    var acceptances: [RiskAcceptance]
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        riskDescription: String? = nil,
        initialLikelihood: Int = 3,
        initialImpact: Int = 3,
        currentLikelihood: Int = 3,
        currentImpact: Int = 3,
        residualLikelihood: Int = 2,
        residualImpact: Int = 2,
        treatment: RiskTreatment = .mitigate,
        treatmentDescription: String? = nil,
        identifiedDate: Date = Date(),
        reviewDate: Date? = nil,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.riskDescription = riskDescription
        self.initialLikelihood = max(1, min(5, initialLikelihood))
        self.initialImpact = max(1, min(5, initialImpact))
        self.currentLikelihood = max(1, min(5, currentLikelihood))
        self.currentImpact = max(1, min(5, currentImpact))
        self.residualLikelihood = max(1, min(5, residualLikelihood))
        self.residualImpact = max(1, min(5, residualImpact))
        self.treatment = treatment
        self.treatmentDescription = treatmentDescription
        self.identifiedDate = identifiedDate
        self.reviewDate = reviewDate
        self.scope = scope
        
        self.scenarios = []
        self.treatmentPlans = []
        self.acceptances = []
    }
    
    // Évaluations structurées
    var initialAssessment: RiskAssessment {
        RiskAssessment(likelihood: initialLikelihood, impact: initialImpact)
    }
    
    var currentAssessment: RiskAssessment {
        RiskAssessment(likelihood: currentLikelihood, impact: currentImpact)
    }
    
    var residualAssessment: RiskAssessment {
        RiskAssessment(likelihood: residualLikelihood, impact: residualImpact)
    }
    
    // Niveaux de risque
    var initialLevel: RiskLevel {
        initialAssessment.level
    }
    
    var currentLevel: RiskLevel {
        currentAssessment.level
    }
    
    var residualLevel: RiskLevel {
        residualAssessment.level
    }
    
    /// Indique si le risque est en retard de revue
    var isReviewOverdue: Bool {
        guard let review = reviewDate else { return false }
        return Date() > review
    }
    
    /// Pourcentage de réduction du risque (initial -> résiduel)
    var reductionPercentage: Double {
        let initial = Double(initialAssessment.score)
        let residual = Double(residualAssessment.score)
        guard initial > 0 else { return 0 }
        return ((initial - residual) / initial) * 100
    }
}

extension Risk: GRCModel {}
