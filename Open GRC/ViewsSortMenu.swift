//
//  ViewsSortMenu.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI

// MARK: - Sort Direction

enum SortDirection {
    case ascending, descending

    var icon: String {
        switch self {
        case .ascending: return "arrow.up"
        case .descending: return "arrow.down"
        }
    }

    var label: String {
        switch self {
        case .ascending: return "Croissant"
        case .descending: return "Décroissant"
        }
    }

    var orderingPrefix: String {
        switch self {
        case .ascending: return ""
        case .descending: return "-"
        }
    }

    mutating func toggle() {
        self = self == .ascending ? .descending : .ascending
    }
}

// MARK: - Sort Option Protocol

protocol SortOption: Hashable, CaseIterable {
    var label: String { get }
    var apiField: String { get }
    var icon: String { get }
}

// MARK: - Concrete Sort Fields

enum ScopeSortField: CaseIterable, SortOption {
    case name, createdAt, reference, status

    var label: String {
        switch self {
        case .name: return "Nom"
        case .createdAt: return "Date de création"
        case .reference: return "Référence"
        case .status: return "Statut"
        }
    }

    var apiField: String {
        switch self {
        case .name: return "name"
        case .createdAt: return "created_at"
        case .reference: return "reference"
        case .status: return "status"
        }
    }

    var icon: String {
        switch self {
        case .name: return "textformat"
        case .createdAt: return "calendar"
        case .reference: return "number"
        case .status: return "circle.fill"
        }
    }
}

enum SiteSortField: CaseIterable, SortOption {
    case name, createdAt, city, country, status

    var label: String {
        switch self {
        case .name: return "Nom"
        case .createdAt: return "Date de création"
        case .city: return "Ville"
        case .country: return "Pays"
        case .status: return "Statut"
        }
    }

    var apiField: String {
        switch self {
        case .name: return "name"
        case .createdAt: return "created_at"
        case .city: return "city"
        case .country: return "country"
        case .status: return "status"
        }
    }

    var icon: String {
        switch self {
        case .name: return "textformat"
        case .createdAt: return "calendar"
        case .city: return "building.2"
        case .country: return "globe"
        case .status: return "circle.fill"
        }
    }
}

enum SupplierSortField: CaseIterable, SortOption {
    case name, createdAt, criticality, status

    var label: String {
        switch self {
        case .name: return "Nom"
        case .createdAt: return "Date de création"
        case .criticality: return "Criticité"
        case .status: return "Statut"
        }
    }

    var apiField: String {
        switch self {
        case .name: return "name"
        case .createdAt: return "created_at"
        case .criticality: return "criticality"
        case .status: return "status"
        }
    }

    var icon: String {
        switch self {
        case .name: return "textformat"
        case .createdAt: return "calendar"
        case .criticality: return "exclamationmark.triangle"
        case .status: return "circle.fill"
        }
    }
}

// MARK: - Sort Menu Button

struct SortMenuButton<F: SortOption>: View {
    @Binding var field: F
    @Binding var direction: SortDirection

    var body: some View {
        Menu {
            Section("Trier par") {
                ForEach(Array(F.allCases), id: \.self) { option in
                    Button {
                        if field == option {
                            direction.toggle()
                        } else {
                            field = option
                            direction = .ascending
                        }
                    } label: {
                        Label {
                            Text(option.label)
                        } icon: {
                            Image(systemName: field == option ? direction.icon : option.icon)
                        }
                    }
                }
            }

            Section("Direction") {
                Button {
                    direction = .ascending
                } label: {
                    Label("Croissant", systemImage: "arrow.up")
                }
                .disabled(direction == .ascending)

                Button {
                    direction = .descending
                } label: {
                    Label("Décroissant", systemImage: "arrow.down")
                }
                .disabled(direction == .descending)
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
    }
}

// MARK: - Helper

func orderingParameter<F: SortOption>(field: F, direction: SortDirection) -> String {
    "&ordering=\(direction.orderingPrefix)\(field.apiField)"
}
