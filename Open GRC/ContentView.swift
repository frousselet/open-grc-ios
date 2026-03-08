//
//  ContentView.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard
            DashboardView()
                .tabItem {
                    Label("Tableau de bord", systemImage: "chart.bar.fill")
                }
                .tag(0)
            
            // Governance
            GovernanceView()
                .tabItem {
                    Label("Gouvernance", systemImage: "building.columns.fill")
                }
                .tag(1)
            
            // Assets
            AssetsView()
                .tabItem {
                    Label("Actifs", systemImage: "cube.box.fill")
                }
                .tag(2)
            
            // Risks
            RisksView()
                .tabItem {
                    Label("Risques", systemImage: "exclamationmark.shield.fill")
                }
                .tag(3)
            
            // Compliance
            ComplianceView()
                .tabItem {
                    Label("Conformité", systemImage: "checkmark.seal.fill")
                }
                .tag(4)
        }
    }
}

// MARK: - Dashboard View

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AuthService.self) private var authService
    @Query private var scopes: [Scope]
    @Query private var risks: [Risk]
    @Query private var frameworks: [Framework]
    @Query private var objectives: [Objective]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // En-tête
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tableau de bord")
                            .font(.largeTitle)
                            .bold()
                        Text("Vue d'ensemble de votre système GRC")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()

                    // KPI Cards
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        KPICard(
                            title: "Périmètres",
                            value: "\(scopes.count)",
                            icon: "building.columns.fill",
                            color: .blue
                        )

                        KPICard(
                            title: "Risques actifs",
                            value: "\(activeRisks.count)",
                            icon: "exclamationmark.shield.fill",
                            color: riskColor
                        )

                        KPICard(
                            title: "Référentiels",
                            value: "\(frameworks.count)",
                            icon: "doc.text.fill",
                            color: .green
                        )

                        KPICard(
                            title: "Objectifs",
                            value: "\(objectives.count)",
                            icon: "target",
                            color: .purple
                        )
                    }
                    .padding(.horizontal)

                    // Risques critiques
                    if !criticalRisks.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Risques critiques")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(criticalRisks.prefix(5)) { risk in
                                RiskRowView(risk: risk)
                            }
                        }
                    }

                    // Objectifs en cours
                    if !objectives.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Objectifs en cours")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(objectives.prefix(5)) { objective in
                                ObjectiveRowView(objective: objective)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    UserMenuButton(authService: authService)
                }
            }
        }
    }
    
    private var activeRisks: [Risk] {
        risks.filter { $0.isActive }
    }
    
    private var criticalRisks: [Risk] {
        activeRisks.filter { $0.currentLevel == .critical || $0.currentLevel == .high }
            .sorted { $0.currentAssessment.score > $1.currentAssessment.score }
    }
    
    private var riskColor: Color {
        if criticalRisks.count > 0 {
            return .red
        } else if activeRisks.count > 10 {
            return .orange
        } else {
            return .green
        }
    }
}

// MARK: - KPI Card

struct KPICard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 32, weight: .bold))
            
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Risk Row View

struct RiskRowView: View {
    let risk: Risk
    
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Color(risk.currentLevel.color))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(risk.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("Score: \(risk.currentAssessment.score)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Text(risk.currentLevel.displayName)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(risk.currentLevel.color).opacity(0.2))
                .foregroundStyle(Color(risk.currentLevel.color))
                .cornerRadius(6)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

// MARK: - Objective Row View

struct ObjectiveRowView: View {
    let objective: Objective
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: objective.objectiveType.icon)
                    .foregroundStyle(.blue)
                
                Text(objective.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                if objective.isAchieved {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
            
            if let progress = objective.targetValue {
                ProgressView(value: objective.progressPercentage, total: 100)
                    .tint(objective.isOverdue ? .red : .blue)
                
                HStack {
                    Text("\(Int(objective.progressPercentage))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    if let current = objective.currentValue, let unit = objective.kpiUnit {
                        Text("\(Int(current)) / \(Int(progress)) \(unit)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

// MARK: - Placeholder Views

struct GovernanceView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Périmètres") {
                    Text("Liste des périmètres")
                }
                NavigationLink("Sites") {
                    Text("Liste des sites")
                }
                NavigationLink("Enjeux") {
                    Text("Liste des enjeux")
                }
                NavigationLink("Parties intéressées") {
                    Text("Liste des parties intéressées")
                }
                NavigationLink("Objectifs") {
                    Text("Liste des objectifs")
                }
                NavigationLink("Activités") {
                    Text("Liste des activités")
                }
            }
            .navigationTitle("Gouvernance")
        }
    }
}

struct AssetsView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Actifs essentiels") {
                    Text("Liste des actifs essentiels")
                }
                NavigationLink("Actifs de support") {
                    Text("Liste des actifs de support")
                }
                NavigationLink("Dépendances") {
                    Text("Carte des dépendances")
                }
                NavigationLink("Groupes d'actifs") {
                    Text("Liste des groupes")
                }
            }
            .navigationTitle("Actifs")
        }
    }
}

struct RisksView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Registre des risques") {
                    Text("Liste des risques")
                }
                NavigationLink("Menaces") {
                    Text("Catalogue des menaces")
                }
                NavigationLink("Vulnérabilités") {
                    Text("Catalogue des vulnérabilités")
                }
                NavigationLink("Scénarios") {
                    Text("Scénarios de risques")
                }
                NavigationLink("Plans de traitement") {
                    Text("Liste des plans")
                }
                NavigationLink("Matrice de risques") {
                    Text("Visualisation matricielle")
                }
            }
            .navigationTitle("Risques")
        }
    }
}

struct ComplianceView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Référentiels") {
                    Text("Liste des référentiels")
                }
                NavigationLink("Exigences") {
                    Text("Liste des exigences")
                }
                NavigationLink("Évaluations") {
                    Text("Évaluations de conformité")
                }
                NavigationLink("Plans d'action") {
                    Text("Plans d'action gap")
                }
                NavigationLink("Mappings") {
                    Text("Correspondances inter-référentiels")
                }
            }
            .navigationTitle("Conformité")
        }
    }
}

// MARK: - User Menu Button

struct UserMenuButton: View {
    let authService: AuthService

    var body: some View {
        Menu {
            if let user = authService.currentUser {
                Section {
                    Label(user.displayName, systemImage: "person.fill")
                    if let jobTitle = user.jobTitle {
                        Label(jobTitle, systemImage: "briefcase.fill")
                    }
                }
            }

            Section {
                Button(role: .destructive) {
                    authService.logout()
                } label: {
                    Label("Se déconnecter", systemImage: "rectangle.portrait.and.arrow.right")
                }

                Button(role: .destructive) {
                    authService.switchInstance()
                } label: {
                    Label("Changer d'instance", systemImage: "server.rack")
                }
            }
        } label: {
            if let user = authService.currentUser {
                Text(user.initials)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(GRCTheme.primaryBlue)
                    .clipShape(Circle())
            } else {
                Image(systemName: "person.circle.fill")
                    .font(.title3)
                    .foregroundStyle(GRCTheme.primaryBlue)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Scope.self, inMemory: true)
        .environment(AuthService())
}
