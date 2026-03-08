//
//  Open_GRCApp.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI
import SwiftData

@main
struct Open_GRCApp: App {
    @State private var authService = AuthService()

    var sharedModelContainer: ModelContainer = {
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
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            Group {
                switch authService.state {
                case .authenticated:
                    ContentView()
                case .unconfigured, .unauthenticated, .authenticating:
                    ServerSetupView()
                }
            }
            .environment(authService)
            .task {
                authService.loadStoredConfiguration()
                if authService.state == .authenticated {
                    await authService.validateToken()
                }
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
