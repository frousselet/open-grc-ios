//
//  ServicesAPIClient.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import Foundation

/// Erreurs de l'API Open GRC
enum APIError: LocalizedError {
    case notConfigured
    case invalidURL
    case unauthorized
    case forbidden
    case notFound
    case serverError(Int)
    case networkError(Error)
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "L'URL du serveur n'est pas configurée."
        case .invalidURL:
            return "L'URL du serveur est invalide."
        case .unauthorized:
            return "Session expirée. Veuillez vous reconnecter."
        case .forbidden:
            return "Accès refusé. Vous n'avez pas les permissions nécessaires."
        case .notFound:
            return "Ressource introuvable sur le serveur."
        case .serverError(let code):
            return "Erreur serveur (\(code)). Réessayez plus tard."
        case .networkError:
            return "Impossible de contacter le serveur. Vérifiez votre connexion."
        case .decodingError:
            return "Réponse du serveur inattendue."
        }
    }
}

/// Wrapper pour les réponses standard de l'API Open GRC : {"status": "...", "data": ...}
struct APIResponse<T: Decodable>: Decodable {
    let status: String
    let data: T
}

/// Client HTTP pour l'API Open GRC
struct APIClient {

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }()

    /// Crée une requête authentifiée (avec Bearer token)
    func authenticatedRequest(path: String, method: String = "GET", body: Data? = nil) throws -> URLRequest {
        guard let baseURL = KeychainService.read(.instanceURL) else {
            throw APIError.notConfigured
        }
        guard let token = KeychainService.read(.accessToken) else {
            throw APIError.unauthorized
        }

        var request = try buildRequest(baseURL: baseURL, path: path, method: method, body: body)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }

    /// Crée une requête non authentifiée (échange de token, etc.)
    func unauthenticatedRequest(path: String, method: String = "POST", body: Data? = nil) throws -> URLRequest {
        guard let baseURL = KeychainService.read(.instanceURL) else {
            throw APIError.notConfigured
        }
        return try buildRequest(baseURL: baseURL, path: path, method: method, body: body)
    }

    /// Exécute une requête et décode la réponse
    func execute<T: Decodable>(_ request: URLRequest) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(URLError(.badServerResponse))
        }

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            throw APIError.unauthorized
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        default:
            throw APIError.serverError(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Private

    private func buildRequest(baseURL: String, path: String, method: String, body: Data?) throws -> URLRequest {
        // Normaliser l'URL de base (enlever le trailing slash)
        let base = baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL
        guard let url = URL(string: "\(base)\(path)") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = body
        return request
    }
}
