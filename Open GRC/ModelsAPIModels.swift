//
//  ModelsAPIModels.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation

/// Réponse paginée standard de l'API Open GRC
struct PaginatedResponse<T: Decodable>: Decodable {
    let status: String
    let data: [T]
    let meta: PaginationMeta
}

struct PaginationMeta: Decodable {
    let page: Int
    let pageSize: Int
    let totalCount: Int
    let totalPages: Int
}

/// Site (réponse API)
struct APISite: Codable, Identifiable {
    let id: String
    let reference: String?
    let name: String
    let description: String?
    let type: String?
    let status: String
    let address: String?
    let city: String?
    let country: String?
    let isApproved: Bool
    let createdAt: String
}

/// Fournisseur (réponse API liste — SupplierListSerializer)
struct APISupplier: Codable, Identifiable {
    let id: String
    let scopes: [String]
    let reference: String?
    let name: String
    let type: String?
    let criticality: String?
    let owner: String?
    let ownerName: String?
    let logo32: String?
    let status: String
    let contractEndDate: String?
    let requirementCount: Int
    let createdAt: String
}

/// Fournisseur détail (réponse API — SupplierSerializer)
struct APISupplierDetail: Codable, Identifiable {
    let id: String
    let reference: String?
    let name: String
    let description: String?
    let type: Int?
    let criticality: String?
    let status: String
    let contactName: String?
    let contactEmail: String?
    let contactPhone: String?
    let website: String?
    let address: String?
    let country: String?
    let contractReference: String?
    let contractStartDate: String?
    let contractEndDate: String?
    let notes: String?
    let isApproved: Bool?
    let createdAt: String?
    let updatedAt: String?
}

/// Payload pour PATCH fournisseur (champs éditables uniquement)
struct SupplierUpdatePayload: Encodable {
    var name: String?
    var description: String?
    var criticality: String?
    var status: String?
    var contactName: String?
    var contactEmail: String?
    var contactPhone: String?
    var website: String?
    var address: String?
    var country: String?
    var contractReference: String?
    var contractStartDate: String?
    var contractEndDate: String?
    var notes: String?
}

/// Périmètre (réponse API — pas un @Model SwiftData)
struct APIScope: Codable, Identifiable {
    let id: String
    let reference: String?
    let name: String
    let description: String?
    let status: String
    let type: String?
    let version: Int
    let parentScopeName: String?
    let effectiveDate: String?
    let reviewDate: String?
    let isApproved: Bool
    let createdAt: String
}
