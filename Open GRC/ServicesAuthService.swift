//
//  ServicesAuthService.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import AuthenticationServices
import CryptoKit
import Foundation

/// États d'authentification de l'application
enum AuthState: Equatable {
    case unconfigured
    case unauthenticated
    case authenticating
    case authenticated
}

/// Service d'authentification OAuth 2.0 PKCE
@Observable
final class AuthService: NSObject {

    // MARK: - Propriétés observables

    var state: AuthState = .unconfigured
    var currentUser: AuthUser?
    var errorMessage: String?

    // MARK: - Private

    private let apiClient = APIClient()
    private static let callbackScheme = "opengrc"
    private static let redirectURI = "opengrc://oauth/callback"

    // MARK: - Configuration

    /// Charge la configuration stockée en Keychain au démarrage
    func loadStoredConfiguration() {
        let hasURL = KeychainService.read(.instanceURL) != nil
        let hasClientID = KeychainService.read(.clientID) != nil
        let hasToken = KeychainService.read(.accessToken) != nil

        if hasToken && hasURL && hasClientID {
            state = .authenticated
        } else if hasURL && hasClientID {
            state = .unauthenticated
        } else {
            state = .unconfigured
        }
    }

    /// Sauvegarde la configuration serveur
    func configure(instanceURL: String, clientID: String, clientSecret: String) {
        // Normaliser l'URL (ajouter https:// si manquant, enlever trailing slash)
        var url = instanceURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if !url.hasPrefix("http://") && !url.hasPrefix("https://") {
            url = "https://\(url)"
        }
        if url.hasSuffix("/") {
            url = String(url.dropLast())
        }

        KeychainService.save(url, for: .instanceURL)
        KeychainService.save(clientID.trimmingCharacters(in: .whitespacesAndNewlines), for: .clientID)
        KeychainService.save(clientSecret.trimmingCharacters(in: .whitespacesAndNewlines), for: .clientSecret)
        state = .unauthenticated
    }

    // MARK: - OAuth PKCE Flow

    /// Lance le flux OAuth PKCE via ASWebAuthenticationSession
    func login() async {
        guard let instanceURL = KeychainService.read(.instanceURL),
              let clientID = KeychainService.read(.clientID),
              let clientSecret = KeychainService.read(.clientSecret) else {
            errorMessage = "Configuration serveur manquante."
            state = .unconfigured
            return
        }

        state = .authenticating
        errorMessage = nil

        // 1. Générer code_verifier et code_challenge
        let codeVerifier = Self.generateCodeVerifier()
        let codeChallenge = Self.computeCodeChallenge(from: codeVerifier)
        let stateParam = UUID().uuidString

        // 2. Construire l'URL d'autorisation
        var components = URLComponents(string: "\(instanceURL)/authorize")
        components?.queryItems = [
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "code_challenge", value: codeChallenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "redirect_uri", value: Self.redirectURI),
            URLQueryItem(name: "state", value: stateParam),
        ]

        guard let authURL = components?.url else {
            errorMessage = "Impossible de construire l'URL d'autorisation."
            state = .unauthenticated
            return
        }

        // 3. Ouvrir le navigateur intégré
        let callbackURL: URL
        do {
            callbackURL = try await startWebAuthSession(url: authURL)
        } catch {
            if (error as? ASWebAuthenticationSessionError)?.code == .canceledLogin {
                state = .unauthenticated
                return
            }
            errorMessage = "Authentification annulée ou échouée."
            state = .unauthenticated
            return
        }

        // 4. Extraire le code d'autorisation
        guard let callbackComponents = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false),
              let code = callbackComponents.queryItems?.first(where: { $0.name == "code" })?.value,
              let returnedState = callbackComponents.queryItems?.first(where: { $0.name == "state" })?.value,
              returnedState == stateParam else {
            errorMessage = "Réponse d'autorisation invalide."
            state = .unauthenticated
            return
        }

        // 5. Échanger le code contre un token
        do {
            try await exchangeCodeForToken(code: code, codeVerifier: codeVerifier, clientID: clientID, clientSecret: clientSecret)
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? "Erreur lors de l'échange du token."
            state = .unauthenticated
            return
        }

        // 6. Récupérer les infos utilisateur
        do {
            try await fetchCurrentUser()
            state = .authenticated
        } catch {
            errorMessage = (error as? APIError)?.errorDescription ?? "Impossible de récupérer votre profil."
            state = .unauthenticated
        }
    }

    /// Vérifie le token existant au lancement (GET /api/v1/auth/me/)
    func validateToken() async {
        guard KeychainService.read(.accessToken) != nil else { return }

        do {
            try await fetchCurrentUser()
            state = .authenticated
        } catch let error as APIError where error == .unauthorized {
            // Token invalide → retour login
            KeychainService.delete(.accessToken)
            state = .unauthenticated
        } catch {
            // Erreur réseau → on reste connecté (mode optimiste)
            // L'utilisateur est déjà en .authenticated depuis loadStoredConfiguration
        }
    }

    /// Déconnexion — efface le token mais garde URL + clientID
    func logout() {
        KeychainService.delete(.accessToken)
        currentUser = nil
        state = .unauthenticated
    }

    /// Changer d'instance — efface tout le Keychain
    func switchInstance() {
        KeychainService.deleteAll()
        currentUser = nil
        state = .unconfigured
    }

    // MARK: - Private helpers

    private func fetchCurrentUser() async throws {
        let request = try apiClient.authenticatedRequest(path: "/api/v1/auth/me/")
        let response: APIResponse<AuthUser> = try await apiClient.execute(request)
        currentUser = response.data
    }

    /// Échange le code d'autorisation contre un access token
    private func exchangeCodeForToken(code: String, codeVerifier: String, clientID: String, clientSecret: String) async throws {
        let bodyParams = [
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": Self.redirectURI,
            "client_id": clientID,
            "client_secret": clientSecret,
            "code_verifier": codeVerifier,
        ]
        let bodyData = try JSONSerialization.data(withJSONObject: bodyParams)

        let request = try apiClient.unauthenticatedRequest(
            path: "/api/v1/oauth/token/",
            method: "POST",
            body: bodyData
        )

        struct TokenResponse: Decodable {
            let accessToken: String
        }

        let response: TokenResponse = try await apiClient.execute(request)
        KeychainService.save(response.accessToken, for: .accessToken)
    }

    /// Démarre ASWebAuthenticationSession sur le MainActor
    private func startWebAuthSession(url: URL) async throws -> URL {
        try await withCheckedThrowingContinuation { continuation in
            let session = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: Self.callbackScheme
            ) { callbackURL, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let callbackURL {
                    continuation.resume(returning: callbackURL)
                } else {
                    continuation.resume(throwing: APIError.networkError(URLError(.badServerResponse)))
                }
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            if !session.start() {
                continuation.resume(throwing: APIError.networkError(URLError(.unknown)))
            }
        }
    }

    // MARK: - PKCE helpers

    /// Génère un code_verifier aléatoire (64 octets → base64url)
    private static func generateCodeVerifier() -> String {
        var bytes = [UInt8](repeating: 0, count: 64)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes).base64URLEncoded()
    }

    /// Calcule code_challenge = base64url(SHA256(code_verifier))
    private static func computeCodeChallenge(from verifier: String) -> String {
        let data = Data(verifier.utf8)
        let hash = SHA256.hash(data: data)
        return Data(hash).base64URLEncoded()
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding

extension AuthService: ASWebAuthenticationPresentationContextProviding {
    nonisolated func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        MainActor.assumeIsolated {
            #if os(macOS)
            return NSApplication.shared.keyWindow ?? NSWindow()
            #else
            return UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first(where: \.isKeyWindow) ?? UIWindow()
            #endif
        }
    }
}

// MARK: - Equatable conformance for APIError (for pattern matching)

extension APIError: Equatable {
    static func == (lhs: APIError, rhs: APIError) -> Bool {
        switch (lhs, rhs) {
        case (.notConfigured, .notConfigured),
             (.invalidURL, .invalidURL),
             (.unauthorized, .unauthorized),
             (.forbidden, .forbidden),
             (.notFound, .notFound):
            return true
        case (.serverError(let a), .serverError(let b)):
            return a == b
        default:
            return false
        }
    }
}

// MARK: - Data base64url encoding

private extension Data {
    func base64URLEncoded() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
