//
//  ViewsSupplierListView.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import MapKit
import SwiftUI

struct SupplierListView: View {
    @State private var suppliers: [APISupplier] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var sortField: SupplierSortField = .name
    @State private var sortDirection: SortDirection = .ascending
    @State private var currentPage = 1
    @State private var totalPages = 1
    @State private var totalCount = 0
    @State private var isLoadingMore = false

    private let api = APIClient()
    private let pageSize = 25

    var body: some View {
        Group {
            if isLoading && suppliers.isEmpty {
                ProgressView("Chargement des fournisseurs...")
            } else if let error = errorMessage, suppliers.isEmpty {
                errorView(error)
            } else if suppliers.isEmpty {
                EmptyStateView(
                    icon: "shippingbox.fill",
                    title: "Aucun fournisseur",
                    message: "Aucun fournisseur n'a été trouvé sur le serveur."
                )
            } else {
                supplierList
            }
        }
        .navigationTitle("Fournisseurs")
        .searchable(text: $searchText, prompt: "Rechercher un fournisseur")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                SortMenuButton(field: $sortField, direction: $sortDirection)
            }
        }
        .onChange(of: searchText) {
            Task { await loadSuppliers() }
        }
        .onChange(of: sortField) {
            Task { await loadSuppliers() }
        }
        .onChange(of: sortDirection) {
            Task { await loadSuppliers() }
        }
        .task { await loadSuppliers() }
        .refreshable { await loadSuppliers() }
    }

    // MARK: - Subviews

    private var supplierList: some View {
        ScrollView {
            LazyVStack(spacing: GRCTheme.Spacing.md) {
                // Count header
                Text("\(totalCount) fournisseur\(totalCount > 1 ? "s" : "")")
                    .font(GRCTheme.Typography.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(suppliers) { supplier in
                    NavigationLink(destination: SupplierDetailView(supplier: supplier)) {
                        SupplierRow(supplier: supplier)
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        if supplier.id == suppliers.last?.id {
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
                Task { await loadSuppliers() }
            }
            .buttonStyle(.glassProminent)
            .tint(GRCTheme.primaryBlue)
        }
        .padding(GRCTheme.Spacing.xl)
    }

    // MARK: - Data Loading

    private func loadSuppliers() async {
        isLoading = true
        errorMessage = nil
        currentPage = 1

        do {
            let response = try await fetchPage(page: 1, search: searchText)
            suppliers = response.data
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
            suppliers.append(contentsOf: response.data)
            currentPage = nextPage
            totalPages = response.meta.totalPages
        } catch {
            // Silently fail for pagination
        }

        isLoadingMore = false
    }

    private func fetchPage(page: Int, search: String) async throws -> PaginatedResponse<APISupplier> {
        var path = "/api/v1/assets/suppliers/?page=\(page)&page_size=\(pageSize)"
        if !search.isEmpty {
            let encoded = search.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? search
            path += "&search=\(encoded)"
        }
        path += orderingParameter(field: sortField, direction: sortDirection)
        let request = try api.authenticatedRequest(path: path)
        return try await api.executePaginated(request)
    }
}

// MARK: - Supplier Row

struct SupplierRow: View {
    let supplier: APISupplier

    var body: some View {
        HStack(spacing: GRCTheme.Spacing.md) {
            // Leading icon or logo
            supplierIcon

            // Content
            VStack(alignment: .leading, spacing: GRCTheme.Spacing.xs) {
                if let reference = supplier.reference {
                    Text(reference)
                        .font(GRCTheme.Typography.caption)
                        .foregroundStyle(.tertiary)
                }

                Text(supplier.name)
                    .font(GRCTheme.Typography.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: GRCTheme.Spacing.sm) {
                    if let type = supplier.type {
                        Label(type.capitalized, systemImage: "tag")
                            .font(GRCTheme.Typography.caption)
                            .foregroundStyle(.tertiary)
                    }
                    if let ownerName = supplier.ownerName, !ownerName.isEmpty {
                        Label(ownerName, systemImage: "person")
                            .font(GRCTheme.Typography.caption)
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                    }
                    if supplier.requirementCount > 0 {
                        Label("\(supplier.requirementCount)", systemImage: "checklist")
                            .font(GRCTheme.Typography.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Spacer()

            // Trailing
            VStack(alignment: .trailing, spacing: GRCTheme.Spacing.sm) {
                criticalityBadge
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.quaternary)
            }
        }
        .padding(GRCTheme.Spacing.md)
        .background(Color.secondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: GRCTheme.CornerRadius.large))
    }

    @ViewBuilder
    private var supplierIcon: some View {
        if let logo32 = supplier.logo32,
           let image = Self.imageFromDataURI(logo32) {
            platformImage(image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 32, height: 32)
                .frame(width: 44, height: 44)
                .background(Color.tertiarySystemBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            Image(systemName: "shippingbox.fill")
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(GRCTheme.Module.assets.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private static func imageFromDataURI(_ dataURI: String) -> PlatformImage? {
        guard let commaIndex = dataURI.firstIndex(of: ",") else { return nil }
        let base64 = String(dataURI[dataURI.index(after: commaIndex)...])
        guard let data = Data(base64Encoded: base64) else { return nil }
        return PlatformImage(data: data)
    }

    private var criticalityBadge: some View {
        let (label, color) = criticalityInfo
        return StatusBadge(label, color: color)
    }

    private var criticalityInfo: (String, Color) {
        switch supplier.criticality?.lowercased() {
        case "critical":
            return ("Critique", GRCTheme.Risk.critical)
        case "high":
            return ("Élevée", GRCTheme.Risk.high)
        case "medium":
            return ("Moyenne", GRCTheme.Risk.medium)
        case "low":
            return ("Faible", GRCTheme.Risk.low)
        default:
            return (supplier.criticality?.capitalized ?? supplier.status.capitalized, .gray)
        }
    }
}

// MARK: - Supplier Detail View

struct SupplierDetailView: View {
    let supplier: APISupplier

    @State private var detail: APISupplierDetail?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showEditSheet = false
    @State private var coordinate: CLLocationCoordinate2D?

    private let api = APIClient()

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Chargement…")
            } else if let error = errorMessage {
                VStack(spacing: GRCTheme.Spacing.md) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text(error)
                        .font(GRCTheme.Typography.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Réessayer") {
                        Task { await loadDetail() }
                    }
                    .buttonStyle(.glassProminent)
                    .tint(GRCTheme.primaryBlue)
                }
                .padding(GRCTheme.Spacing.xl)
            } else if let detail {
                detailContent(detail)
            }
        }
        .navigationTitle(supplier.name)
        #if !os(macOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            if detail != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showEditSheet = true
                    } label: {
                        Image(systemName: "pencil")
                    }
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            if let detail {
                SupplierEditView(detail: detail) {
                    Task { await loadDetail() }
                }
            }
        }
        .task {
            await loadDetail()
            await geocodeAddress()
        }
    }

    private func detailContent(_ d: APISupplierDetail) -> some View {
        List {
            // Header
            Section {
                VStack(alignment: .leading, spacing: GRCTheme.Spacing.sm) {
                    HStack(spacing: GRCTheme.Spacing.sm) {
                        detailIcon

                        VStack(alignment: .leading, spacing: 2) {
                            if let reference = d.reference {
                                Text(reference)
                                    .font(GRCTheme.Typography.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(d.name)
                                .font(GRCTheme.Typography.title2)
                        }

                        Spacer()

                        statusBadge(d.status)
                    }
                }
            }

            // Général
            Section("Informations") {
                if let desc = d.description, !desc.isEmpty {
                    VStack(alignment: .leading, spacing: GRCTheme.Spacing.xs) {
                        Text("Description")
                            .foregroundStyle(.secondary)
                        HTMLText(html: desc)
                    }
                }
                if let criticality = d.criticality {
                    DetailRow(label: "Criticité", value: criticalityLabel(criticality))
                }
            }

            // Contact
            if hasContent(d.contactName) || hasContent(d.contactEmail) || hasContent(d.contactPhone) || hasContent(d.website) {
                Section("Contact") {
                    if let v = d.contactName, !v.isEmpty {
                        DetailRow(label: "Nom", value: v)
                    }
                    if let v = d.contactEmail, !v.isEmpty {
                        DetailRow(label: "Email", value: v)
                    }
                    if let v = d.contactPhone, !v.isEmpty {
                        DetailRow(label: "Téléphone", value: v)
                    }
                    if let v = d.website, !v.isEmpty {
                        DetailRow(label: "Site web", value: v)
                    }
                }
            }

            // Localisation
            if hasContent(d.address) || hasContent(d.country) {
                Section("Localisation") {
                    if let v = d.address, !v.isEmpty {
                        DetailRow(label: "Adresse", value: v)
                    }
                    if let v = d.country, !v.isEmpty {
                        DetailRow(label: "Pays", value: v)
                    }
                    if let coordinate {
                        Map(initialPosition: .region(MKCoordinateRegion(
                            center: coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        ))) {
                            Marker(d.name, coordinate: coordinate)
                        }
                        .frame(height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: GRCTheme.CornerRadius.large))
                        .onTapGesture {
                            openInMaps(name: d.name, coordinate: coordinate)
                        }
                    }
                }
            }

            // Contrat
            if hasContent(d.contractReference) || d.contractStartDate != nil || d.contractEndDate != nil {
                Section("Contrat") {
                    if let v = d.contractReference, !v.isEmpty {
                        DetailRow(label: "Référence", value: v)
                    }
                    if let start = d.contractStartDate {
                        DetailRow(label: "Début", value: formattedDate(start))
                    }
                    if let end = d.contractEndDate {
                        DetailRow(label: "Fin", value: formattedDate(end))
                    }
                }
            }

            // Notes
            if let notes = d.notes, !notes.isEmpty {
                Section("Notes") {
                    HTMLText(html: notes)
                }
            }

            // Dates
            Section("Dates") {
                if let createdAt = d.createdAt {
                    DetailRow(label: "Création", value: formattedDate(createdAt))
                }
                if let updatedAt = d.updatedAt {
                    DetailRow(label: "Modification", value: formattedDate(updatedAt))
                }
            }
        }
    }

    // MARK: - Data Loading

    private func loadDetail() async {
        isLoading = true
        errorMessage = nil
        do {
            let request = try api.authenticatedRequest(path: "/api/v1/assets/suppliers/\(supplier.id)/")
            // Try wrapped format first, fall back to direct object
            do {
                let response: APIResponse<APISupplierDetail> = try await api.execute(request)
                detail = response.data
            } catch APIError.decodingError {
                let request = try api.authenticatedRequest(path: "/api/v1/assets/suppliers/\(supplier.id)/")
                detail = try await api.execute(request)
            }
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Geocoding

    private func geocodeAddress() async {
        guard let detail else { return }
        let parts = [detail.address, detail.country].compactMap { $0 }.filter { !$0.isEmpty }
        guard !parts.isEmpty else { return }
        let addressString = parts.joined(separator: ", ")
        do {
            let placemarks = try await CLGeocoder().geocodeAddressString(addressString)
            if let location = placemarks.first?.location {
                coordinate = location.coordinate
            }
        } catch {
            // Geocoding failed — show text only
        }
    }

    private func openInMaps(name: String, coordinate: CLLocationCoordinate2D) {
        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = name
        mapItem.openInMaps()
    }

    // MARK: - Helpers

    @ViewBuilder
    private var detailIcon: some View {
        if let logo32 = supplier.logo32,
           let commaIndex = logo32.firstIndex(of: ","),
           let data = Data(base64Encoded: String(logo32[logo32.index(after: commaIndex)...])),
           let platformImg = PlatformImage(data: data) {
            platformImage(platformImg)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 36, height: 36)
                .frame(width: 48, height: 48)
                .background(Color.tertiarySystemBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            Image(systemName: "shippingbox.fill")
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(GRCTheme.Module.assets.gradient)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func statusBadge(_ status: String) -> some View {
        let (label, color) = statusInfo(status)
        return StatusBadge(label, color: color)
    }

    private func statusInfo(_ status: String) -> (String, Color) {
        switch status.lowercased() {
        case "active":
            return ("Actif", GRCTheme.Status.active)
        case "under_evaluation":
            return ("En évaluation", GRCTheme.Status.submitted)
        case "suspended":
            return ("Suspendu", GRCTheme.Status.deprecated)
        case "archived":
            return ("Archivé", GRCTheme.Status.retired)
        default:
            return (status.capitalized, .gray)
        }
    }

    private func hasContent(_ value: String?) -> Bool {
        guard let value else { return false }
        return !value.isEmpty
    }

    private func criticalityLabel(_ criticality: String) -> String {
        switch criticality.lowercased() {
        case "critical": return "Critique"
        case "high": return "Élevée"
        case "medium": return "Moyenne"
        case "low": return "Faible"
        default: return criticality.capitalized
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

// MARK: - Supplier Edit View

struct SupplierEditView: View {
    let detail: APISupplierDetail
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var description: String
    @State private var criticality: String
    @State private var status: String
    @State private var contactName: String
    @State private var contactEmail: String
    @State private var contactPhone: String
    @State private var website: String
    @State private var address: String
    @State private var country: String
    @State private var contractReference: String
    @State private var contractStartDate: Date?
    @State private var contractEndDate: Date?
    @State private var hasStartDate: Bool
    @State private var hasEndDate: Bool
    @State private var notes: String

    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var showError = false

    private let api = APIClient()

    private static let criticalityOptions = [
        ("low", "Faible"),
        ("medium", "Moyenne"),
        ("high", "Élevée"),
        ("critical", "Critique"),
    ]

    private static let statusOptions = [
        ("active", "Actif"),
        ("under_evaluation", "En évaluation"),
        ("suspended", "Suspendu"),
        ("archived", "Archivé"),
    ]

    init(detail: APISupplierDetail, onSaved: @escaping () -> Void) {
        self.detail = detail
        self.onSaved = onSaved
        _name = State(initialValue: detail.name)
        _description = State(initialValue: detail.description ?? "")
        _criticality = State(initialValue: detail.criticality ?? "low")
        _status = State(initialValue: detail.status)
        _contactName = State(initialValue: detail.contactName ?? "")
        _contactEmail = State(initialValue: detail.contactEmail ?? "")
        _contactPhone = State(initialValue: detail.contactPhone ?? "")
        _website = State(initialValue: detail.website ?? "")
        _address = State(initialValue: detail.address ?? "")
        _country = State(initialValue: detail.country ?? "")
        _contractReference = State(initialValue: detail.contractReference ?? "")
        _notes = State(initialValue: detail.notes ?? "")

        let startDate = Self.parseDate(detail.contractStartDate)
        _contractStartDate = State(initialValue: startDate)
        _hasStartDate = State(initialValue: startDate != nil)

        let endDate = Self.parseDate(detail.contractEndDate)
        _contractEndDate = State(initialValue: endDate)
        _hasEndDate = State(initialValue: endDate != nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Général") {
                    TextField("Nom", text: $name)
                    TextField("Description", text: $description)
                    Picker("Criticité", selection: $criticality) {
                        ForEach(Self.criticalityOptions, id: \.0) { value, label in
                            Text(label).tag(value)
                        }
                    }
                    Picker("Statut", selection: $status) {
                        ForEach(Self.statusOptions, id: \.0) { value, label in
                            Text(label).tag(value)
                        }
                    }
                }

                Section("Contact") {
                    TextField("Nom du contact", text: $contactName)
                    TextField("Email", text: $contactEmail)
                        .textContentType(.emailAddress)
                        #if !os(macOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        #endif
                    TextField("Téléphone", text: $contactPhone)
                        .textContentType(.telephoneNumber)
                        #if !os(macOS)
                        .keyboardType(.phonePad)
                        #endif
                    TextField("Site web", text: $website)
                        #if !os(macOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                        #endif
                }

                Section("Localisation") {
                    TextField("Adresse", text: $address)
                    TextField("Pays", text: $country)
                }

                Section("Contrat") {
                    TextField("Référence contrat", text: $contractReference)

                    Toggle("Date de début", isOn: $hasStartDate)
                    if hasStartDate {
                        DatePicker(
                            "Début",
                            selection: Binding(
                                get: { contractStartDate ?? Date() },
                                set: { contractStartDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }

                    Toggle("Date de fin", isOn: $hasEndDate)
                    if hasEndDate {
                        DatePicker(
                            "Fin",
                            selection: Binding(
                                get: { contractEndDate ?? Date() },
                                set: { contractEndDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("Modifier le fournisseur")
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        Task { await save() }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || isSaving)
                }
            }
            .overlay {
                if isSaving {
                    ProgressView("Enregistrement…")
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .alert("Erreur", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage ?? "Une erreur est survenue.")
            }
        }
    }

    // MARK: - Save

    private func save() async {
        isSaving = true
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"

        let payload = SupplierUpdatePayload(
            name: name,
            description: description,
            criticality: criticality,
            status: status,
            contactName: contactName,
            contactEmail: contactEmail,
            contactPhone: contactPhone,
            website: website,
            address: address,
            country: country,
            contractReference: contractReference,
            contractStartDate: hasStartDate ? df.string(from: contractStartDate ?? Date()) : nil,
            contractEndDate: hasEndDate ? df.string(from: contractEndDate ?? Date()) : nil,
            notes: notes
        )

        do {
            // Try wrapped format, fall back to direct object
            do {
                let _: APIResponse<APISupplierDetail> = try await api.executeUpdate(
                    path: "/api/v1/assets/suppliers/\(detail.id)/",
                    body: payload
                )
            } catch APIError.decodingError {
                let _: APISupplierDetail = try await api.executeUpdate(
                    path: "/api/v1/assets/suppliers/\(detail.id)/",
                    body: payload
                )
            }
            onSaved()
            dismiss()
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            showError = true
        }
        isSaving = false
    }

    // MARK: - Helpers

    private static func parseDate(_ string: String?) -> Date? {
        guard let string, !string.isEmpty else { return nil }
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        return df.date(from: string)
    }
}
