//
//  ViewsScopeListView.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI

struct ScopeListView: View {
    @State private var scopes: [APIScope] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var sortField: ScopeSortField = .name
    @State private var sortDirection: SortDirection = .ascending
    @State private var currentPage = 1
    @State private var totalPages = 1
    @State private var totalCount = 0
    @State private var isLoadingMore = false

    private let api = APIClient()
    private let pageSize = 25

    var body: some View {
        Group {
            if isLoading && scopes.isEmpty {
                ProgressView("Chargement des périmètres...")
            } else if let error = errorMessage, scopes.isEmpty {
                errorView(error)
            } else if scopes.isEmpty {
                EmptyStateView(
                    icon: GRCTheme.Icons.scope,
                    title: "Aucun périmètre",
                    message: "Aucun périmètre n'a été trouvé sur le serveur."
                )
            } else {
                scopeList
            }
        }
        .navigationTitle("Périmètres")
        .searchable(text: $searchText, prompt: "Rechercher un périmètre")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                SortMenuButton(field: $sortField, direction: $sortDirection)
            }
        }
        .onChange(of: searchText) {
            Task { await search() }
        }
        .onChange(of: sortField) {
            Task { await loadScopes() }
        }
        .onChange(of: sortDirection) {
            Task { await loadScopes() }
        }
        .task { await loadScopes() }
        .refreshable { await loadScopes() }
    }

    // MARK: - Subviews

    private var scopeList: some View {
        ScrollView {
            LazyVStack(spacing: GRCTheme.Spacing.md) {
                // Count header
                Text("\(totalCount) périmètre\(totalCount > 1 ? "s" : "")")
                    .font(GRCTheme.Typography.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(scopes) { scope in
                    NavigationLink(destination: ScopeDetailView(scope: scope)) {
                        ScopeRow(scope: scope)
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        if scope.id == scopes.last?.id {
                            Task { await loadMore() }
                        }
                    }
                }

                if isLoadingMore {
                    ProgressView()
                        .padding()
                }
            }
            .padding(.horizontal)
            .padding(.top, GRCTheme.Spacing.sm)
        }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: GRCTheme.Spacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(message)
                .font(GRCTheme.Typography.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Réessayer") {
                Task { await loadScopes() }
            }
            .buttonStyle(.glassProminent)
            .tint(GRCTheme.primaryBlue)
        }
        .padding(GRCTheme.Spacing.xl)
    }

    // MARK: - Data Loading

    private func loadScopes() async {
        isLoading = true
        errorMessage = nil
        currentPage = 1

        do {
            let response = try await fetchPage(page: 1, search: searchText)
            scopes = response.data
            totalPages = response.meta.totalPages
            totalCount = response.meta.totalCount
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }

        isLoading = false
    }

    private func loadMore() async {
        guard !isLoadingMore, currentPage < totalPages else { return }
        isLoadingMore = true

        let nextPage = currentPage + 1
        do {
            let response = try await fetchPage(page: nextPage, search: searchText)
            scopes.append(contentsOf: response.data)
            currentPage = nextPage
            totalPages = response.meta.totalPages
        } catch {
            // Silently fail for pagination — existing data remains visible
        }

        isLoadingMore = false
    }

    private func search() async {
        await loadScopes()
    }

    private func fetchPage(page: Int, search: String) async throws -> PaginatedResponse<APIScope> {
        var path = "/api/v1/context/scopes/?page=\(page)&page_size=\(pageSize)"
        if !search.isEmpty {
            let encoded = search.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? search
            path += "&search=\(encoded)"
        }
        path += orderingParameter(field: sortField, direction: sortDirection)
        let request = try api.authenticatedRequest(path: path)
        return try await api.executePaginated(request)
    }
}

// MARK: - Scope Row

struct ScopeRow: View {
    let scope: APIScope

    var body: some View {
        HStack(spacing: GRCTheme.Spacing.md) {
            // Leading icon
            Image(systemName: GRCTheme.Icons.scope)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(GRCTheme.Module.governance.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            // Content
            VStack(alignment: .leading, spacing: GRCTheme.Spacing.xs) {
                if let reference = scope.reference {
                    Text(reference)
                        .font(GRCTheme.Typography.caption)
                        .foregroundStyle(.tertiary)
                }

                Text(scope.name)
                    .font(GRCTheme.Typography.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                if let description = scope.description, !description.isEmpty {
                    Text(description.strippingHTML())
                        .font(GRCTheme.Typography.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if let parent = scope.parentScopeName {
                    Label(parent, systemImage: "arrow.turn.up.left")
                        .font(GRCTheme.Typography.caption)
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer()

            // Trailing
            VStack(alignment: .trailing, spacing: GRCTheme.Spacing.sm) {
                statusBadge
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.quaternary)
            }
        }
        .padding(GRCTheme.Spacing.md)
        .background(Color.secondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: GRCTheme.CornerRadius.large))
    }

    private var statusBadge: some View {
        let (label, color) = statusInfo
        return StatusBadge(label, color: color)
    }

    private var statusInfo: (String, Color) {
        switch scope.status.lowercased() {
        case "active":
            return ("Actif", GRCTheme.Status.active)
        case "draft":
            return ("Brouillon", GRCTheme.Status.draft)
        case "archived":
            return ("Archivé", GRCTheme.Status.retired)
        default:
            return (scope.status.capitalized, .gray)
        }
    }
}

// MARK: - Scope Detail View

struct ScopeDetailView: View {
    let scope: APIScope

    var body: some View {
        List {
            // Header
            Section {
                VStack(alignment: .leading, spacing: GRCTheme.Spacing.sm) {
                    HStack(spacing: GRCTheme.Spacing.sm) {
                        Image(systemName: GRCTheme.Icons.scope)
                            .font(.title2)
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(GRCTheme.Module.governance.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        VStack(alignment: .leading, spacing: 2) {
                            if let reference = scope.reference {
                                Text(reference)
                                    .font(GRCTheme.Typography.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(scope.name)
                                .font(GRCTheme.Typography.title2)
                        }

                        Spacer()

                        statusBadge
                    }

                    if let description = scope.description, !description.isEmpty {
                        HTMLText(html: description)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // Informations
            Section("Informations") {
                if let type = scope.type {
                    DetailRow(label: "Type", value: type)
                }
                DetailRow(label: "Version", value: "\(scope.version)")
                DetailRow(label: "Approuvé", value: scope.isApproved ? "Oui" : "Non")
                if let parent = scope.parentScopeName {
                    DetailRow(label: "Périmètre parent", value: parent)
                }
            }

            // Dates
            Section("Dates") {
                DetailRow(label: "Création", value: formattedDate(scope.createdAt))
                if let effectiveDate = scope.effectiveDate {
                    DetailRow(label: "Date d'effet", value: formattedDate(effectiveDate))
                }
                if let reviewDate = scope.reviewDate {
                    DetailRow(label: "Date de revue", value: formattedDate(reviewDate))
                }
            }
        }
        .navigationTitle(scope.name)
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var statusBadge: some View {
        let (label, color) = statusInfo
        return StatusBadge(label, color: color)
    }

    private var statusInfo: (String, Color) {
        switch scope.status.lowercased() {
        case "active":
            return ("Actif", GRCTheme.Status.active)
        case "draft":
            return ("Brouillon", GRCTheme.Status.draft)
        case "archived":
            return ("Archivé", GRCTheme.Status.retired)
        default:
            return (scope.status.capitalized, .gray)
        }
    }

    private func formattedDate(_ isoString: String) -> String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso.date(from: isoString) {
            return date.formatted(date: .long, time: .omitted)
        }
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        if let date = df.date(from: isoString) {
            return date.formatted(date: .long, time: .omitted)
        }
        return isoString
    }
}

// MARK: - Detail Row

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
        }
    }
}
