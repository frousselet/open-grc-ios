//
//  ViewsServerSetupView.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI

/// Écran de configuration serveur et connexion OAuth
struct ServerSetupView: View {
    @Environment(AuthService.self) private var authService

    @State private var instanceURL: String = ""
    @State private var clientID: String = ""
    @State private var clientSecret: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: GRCTheme.Spacing.xl) {
                    // Header
                    VStack(spacing: GRCTheme.Spacing.md) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 64))
                            .foregroundStyle(GRCTheme.primaryBlue)

                        Text("Open GRC")
                            .font(GRCTheme.Typography.largeTitle)

                        Text("Connectez-vous à votre instance")
                            .font(GRCTheme.Typography.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, GRCTheme.Spacing.xl)

                    // Formulaire
                    VStack(spacing: GRCTheme.Spacing.md) {
                        VStack(alignment: .leading, spacing: GRCTheme.Spacing.xs) {
                            Text("URL du serveur")
                                .font(GRCTheme.Typography.caption)
                                .foregroundStyle(.secondary)

                            TextField("https://grc.exemple.com", text: $instanceURL)
                                .textFieldStyle(.roundedBorder)
                                .textContentType(.URL)
                                .autocorrectionDisabled()
                                #if os(iOS)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.URL)
                                #endif
                        }

                        VStack(alignment: .leading, spacing: GRCTheme.Spacing.xs) {
                            Text("Client ID")
                                .font(GRCTheme.Typography.caption)
                                .foregroundStyle(.secondary)

                            TextField("Votre Client ID", text: $clientID)
                                .textFieldStyle(.roundedBorder)
                                .autocorrectionDisabled()
                                #if os(iOS)
                                .textInputAutocapitalization(.never)
                                #endif
                        }

                        VStack(alignment: .leading, spacing: GRCTheme.Spacing.xs) {
                            Text("Client Secret")
                                .font(GRCTheme.Typography.caption)
                                .foregroundStyle(.secondary)

                            SecureField("Votre Client Secret", text: $clientSecret)
                                .textFieldStyle(.roundedBorder)
                        }
                    }
                    .padding(.horizontal)

                    // Erreur
                    if let error = authService.errorMessage {
                        HStack(spacing: GRCTheme.Spacing.sm) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(GRCTheme.danger)
                            Text(error)
                                .font(GRCTheme.Typography.caption)
                                .foregroundStyle(GRCTheme.danger)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(GRCTheme.danger.opacity(0.1))
                        .cornerRadius(GRCTheme.CornerRadius.medium)
                        .padding(.horizontal)
                    }

                    // Bouton connexion
                    Button {
                        authService.configure(instanceURL: instanceURL, clientID: clientID, clientSecret: clientSecret)
                        Task {
                            await authService.login()
                        }
                    } label: {
                        Group {
                            if authService.state == .authenticating {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Label("Se connecter", systemImage: "arrow.right.circle.fill")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isFormValid ? GRCTheme.primaryBlue : Color.gray)
                        .foregroundStyle(.white)
                        .font(GRCTheme.Typography.headline)
                        .cornerRadius(GRCTheme.CornerRadius.large)
                    }
                    .disabled(!isFormValid || authService.state == .authenticating)
                    .padding(.horizontal)

                    // Aide
                    VStack(alignment: .leading, spacing: GRCTheme.Spacing.sm) {
                        Text("Comment se connecter ?")
                            .font(GRCTheme.Typography.headline)

                        HelpStep(number: "1", text: "Entrez l'URL de votre instance Open GRC")
                        HelpStep(number: "2", text: "Saisissez le Client ID et le Client Secret fournis par votre administrateur")
                        HelpStep(number: "3", text: "Connectez-vous via le navigateur sécurisé")
                    }
                    .padding()
                    .background(Color.secondarySystemBackground)
                    .cornerRadius(GRCTheme.CornerRadius.large)
                    .padding(.horizontal)
                }
                .padding(.bottom, GRCTheme.Spacing.xl)
            }
            #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .onAppear {
                // Pré-remplir depuis le Keychain (cas déconnexion)
                if let storedURL = KeychainService.read(.instanceURL) {
                    instanceURL = storedURL
                }
                if let storedClientID = KeychainService.read(.clientID) {
                    clientID = storedClientID
                }
                if let storedClientSecret = KeychainService.read(.clientSecret) {
                    clientSecret = storedClientSecret
                }
            }
        }
    }

    private var isFormValid: Bool {
        !instanceURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !clientID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !clientSecret.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - Help Step

private struct HelpStep: View {
    let number: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: GRCTheme.Spacing.sm) {
            Text(number)
                .font(GRCTheme.Typography.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(GRCTheme.primaryBlue)
                .clipShape(Circle())

            Text(text)
                .font(GRCTheme.Typography.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ServerSetupView()
        .environment(AuthService())
}
