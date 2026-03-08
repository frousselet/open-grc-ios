//
//  Site.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation
import SwiftData

/// Type de site (physique ou logique)
enum SiteType: String, Codable {
    case physical = "physical"
    case logical = "logical"
}

/// Site physique ou logique (bureaux, datacenters, régions cloud)
@Model
final class Site {
    @Attribute(.unique) var id: UUID
    var version: Int
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    // Informations de base
    var name: String
    var code: String
    var siteType: SiteType
    var siteDescription: String?
    
    // Localisation
    var address: String?
    var city: String?
    var country: String?
    var postalCode: String?
    var latitude: Double?
    var longitude: Double?
    
    // Hiérarchie
    @Relationship(inverse: \Site.children)
    var parent: Site?
    
    @Relationship
    var children: [Site]
    
    // Relations
    @Relationship
    var scope: Scope?
    
    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        siteType: SiteType,
        siteDescription: String? = nil,
        address: String? = nil,
        city: String? = nil,
        country: String? = nil,
        parent: Site? = nil,
        scope: Scope? = nil
    ) {
        self.id = id
        self.version = 1
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        
        self.name = name
        self.code = code
        self.siteType = siteType
        self.siteDescription = siteDescription
        self.address = address
        self.city = city
        self.country = country
        self.parent = parent
        self.scope = scope
        
        self.children = []
    }
    
    /// Chemin complet dans la hiérarchie
    var fullPath: String {
        var path = [name]
        var current = parent
        while let parentSite = current {
            path.insert(parentSite.name, at: 0)
            current = parentSite.parent
        }
        return path.joined(separator: " > ")
    }
}

extension Site: GRCModel {}
