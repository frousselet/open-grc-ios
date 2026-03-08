//
//  ViewsSiteListView.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI

struct SiteListView: View {
    @State private var sites: [APISite] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var sortField: SiteSortField = .name
    @State private var sortDirection: SortDirection = .ascending
    @State private var currentPage = 1
    @State private var totalPages = 1
    @State private var totalCount = 0
    @State private var isLoadingMore = false

    private let api = APIClient()
    private let pageSize = 25

    var body: some View {
        Group {
            if isLoading && sites.isEmpty {
                ProgressView("Chargement des sites...")
            } else if let error = errorMessage, sites.isEmpty {
                errorView(error)
            } else if sites.isEmpty {
                EmptyStateView(
                    icon: GRCTheme.Icons.site,
                    title: "Aucun site",
                    message: "Aucun site n'a été trouvé sur le serveur."
                )
            } else {
                siteList
            }
        }
        .navigationTitle("Sites")
        .searchable(text: $searchText, prompt: "Rechercher un site")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                SortMenuButton(field: $sortField, direction: $sortDirection)
            }
        }
        .onChange(of: searchText) {
            Task { await loadSites() }
        }
        .onChange(of: sortField) {
            Task { await loadSites() }
        }
        .onChange(of: sortDirection) {
            Task { await loadSites() }
        }
        .task { await loadSites() }
        .refreshable { await loadSites() }
    }

    // MARK: - Subviews

    private var siteList: some View {
        ScrollView {
            LazyVStack(spacing: GRCTheme.Spacing.md) {
                // Count header
                Text("\(totalCount) site\(totalCount > 1 ? "s" : "")")
                    .font(GRCTheme.Typography.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(sites) { site in
                    NavigationLink(destination: SiteDetailView(site: site)) {
                        SiteRow(site: site)
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        if site.id == sites.last?.id {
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
                Task { await loadSites() }
            }
            .buttonStyle(.glassProminent)
            .tint(GRCTheme.primaryBlue)
        }
        .padding(GRCTheme.Spacing.xl)
    }

    // MARK: - Data Loading

    private func loadSites() async {
        isLoading = true
        errorMessage = nil
        currentPage = 1

        do {
            let response = try await fetchPage(page: 1, search: searchText)
            sites = response.data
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
            sites.append(contentsOf: response.data)
            currentPage = nextPage
            totalPages = response.meta.totalPages
        } catch {
            // Silently fail for pagination
        }

        isLoadingMore = false
    }

    private func fetchPage(page: Int, search: String) async throws -> PaginatedResponse<APISite> {
        var path = "/api/v1/context/sites/?page=\(page)&page_size=\(pageSize)"
        if !search.isEmpty {
            let encoded = search.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? search
            path += "&search=\(encoded)"
        }
        path += orderingParameter(field: sortField, direction: sortDirection)
        let request = try api.authenticatedRequest(path: path)
        return try await api.executePaginated(request)
    }
}

// MARK: - Site Row

struct SiteRow: View {
    let site: APISite

    var body: some View {
        HStack(spacing: GRCTheme.Spacing.md) {
            // Leading icon
            Image(systemName: GRCTheme.Icons.site)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(GRCTheme.Module.governance.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            // Content
            VStack(alignment: .leading, spacing: GRCTheme.Spacing.xs) {
                if let reference = site.reference {
                    Text(reference)
                        .font(GRCTheme.Typography.caption)
                        .foregroundStyle(.tertiary)
                }

                Text(site.name)
                    .font(GRCTheme.Typography.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                if let description = site.description, !description.isEmpty {
                    Text(description.strippingHTML())
                        .font(GRCTheme.Typography.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: GRCTheme.Spacing.sm) {
                    if let type = site.type {
                        Label(type.capitalized, systemImage: "building.2")
                            .font(GRCTheme.Typography.caption)
                            .foregroundStyle(.tertiary)
                    }
                    if let address = site.address, !address.isEmpty {
                        Label(address, systemImage: "mappin")
                            .font(GRCTheme.Typography.caption)
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                    }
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
        switch site.status.lowercased() {
        case "active":
            return ("Actif", GRCTheme.Status.active)
        case "draft":
            return ("Brouillon", GRCTheme.Status.draft)
        case "archived":
            return ("Archivé", GRCTheme.Status.retired)
        default:
            return (site.status.capitalized, .gray)
        }
    }
}

// MARK: - Site Detail View

struct SiteDetailView: View {
    let site: APISite

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: GRCTheme.Spacing.sm) {
                    HStack(spacing: GRCTheme.Spacing.sm) {
                        Image(systemName: GRCTheme.Icons.site)
                            .font(.title2)
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(GRCTheme.Module.governance.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        VStack(alignment: .leading, spacing: 2) {
                            if let reference = site.reference {
                                Text(reference)
                                    .font(GRCTheme.Typography.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(site.name)
                                .font(GRCTheme.Typography.title2)
                        }

                        Spacer()

                        statusBadge
                    }

                    if let description = site.description, !description.isEmpty {
                        HTMLText(html: description)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Informations") {
                if let type = site.type {
                    DetailRow(label: "Type", value: type.capitalized)
                }
                DetailRow(label: "Approuvé", value: site.isApproved ? "Oui" : "Non")
            }

            Section("Localisation") {
                if let address = site.address, !address.isEmpty {
                    DetailRow(label: "Adresse", value: address)
                }
                if let city = site.city, !city.isEmpty {
                    DetailRow(label: "Ville", value: city)
                }
                if let country = site.country, !country.isEmpty {
                    DetailRow(label: "Pays", value: country)
                }
            }

            Section("Dates") {
                DetailRow(label: "Création", value: formattedDate(site.createdAt))
            }
        }
        .navigationTitle(site.name)
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var statusBadge: some View {
        let (label, color) = statusInfo
        return StatusBadge(label, color: color)
    }

    private var statusInfo: (String, Color) {
        switch site.status.lowercased() {
        case "active":
            return ("Actif", GRCTheme.Status.active)
        case "draft":
            return ("Brouillon", GRCTheme.Status.draft)
        case "archived":
            return ("Archivé", GRCTheme.Status.retired)
        default:
            return (site.status.capitalized, .gray)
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
