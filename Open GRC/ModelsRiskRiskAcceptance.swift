//
//  RiskAcceptance.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Acceptation formelle d'un risque
@Model
final class RiskAcceptance {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var acceptanceDescription: String?
    
    // Dates
    var acceptedDate: Date
    var expiryDate: Date?
    var nextReviewDate: Date?
    
    // Conditions
    var conditions: String?
    
    // Responsables
    var acceptedBy: UUID? // User ID
    var reviewedBy: UUID? // User ID
    
    // Relations
    @Relationship
    var risk: Risk?
    
    init(
        id: UUID = UUID(),
        acceptanceDescription: String? = nil,
        acceptedDate: Date = Date(),
        expiryDate: Date? = nil,
        nextReviewDate: Date? = nil,
        conditions: String? = nil,
        acceptedBy: UUID? = nil,
        reviewedBy: UUID? = nil,
        risk: Risk? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.acceptanceDescription = acceptanceDescription
        self.acceptedDate = acceptedDate
        self.expiryDate = expiryDate
        self.nextReviewDate = nextReviewDate
        self.conditions = conditions
        self.acceptedBy = acceptedBy
        self.reviewedBy = reviewedBy
        self.risk = risk
    }
    
    /// Indique si l'acceptation est expirée
    var isExpired: Bool {
        guard let expiry = expiryDate else { return false }
        return Date() > expiry
    }
    
    /// Indique si une revue est nécessaire
    var needsReview: Bool {
        guard let review = nextReviewDate else { return false }
        return Date() > review
    }
}

extension RiskAcceptance: GRCModel {}
