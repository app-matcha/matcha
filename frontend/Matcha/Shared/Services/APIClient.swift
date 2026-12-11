//
//  APIClient.swift
//  Matcha
//

import Auth
import Foundation

struct APIClient {
    var baseURL = Constants.backendURL
    var auth: AuthClient = AuthService.client
    var session: URLSession = .shared

    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    func request<Response: Decodable>(
        _ method: String,
        _ path: String,
        query: [URLQueryItem] = [],
        body: (any Encodable)? = nil
    ) async throws -> Response {
        try Self.decoder.decode(Response.self, from: await data(method, path, query: query, body: body))
    }

    func request(_ method: String, _ path: String, body: (any Encodable)? = nil) async throws {
        _ = try await data(method, path, query: [], body: body)
    }

    private func data(
        _ method: String,
        _ path: String,
        query: [URLQueryItem],
        body: (any Encodable)?
    ) async throws -> Data {
        guard let url = URL(string: baseURL)?.appending(path: path).appending(queryItems: query) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("Bearer \(try await auth.session.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json, application/problem+json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = try Self.encoder.encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await session.data(for: request)
        guard let status = (response as? HTTPURLResponse)?.statusCode else { throw URLError(.badServerResponse) }
        guard (200..<300).contains(status) else {
            let problem = (try? Self.decoder.decode(APIProblem.self, from: data)) ?? APIProblem(status: status)
            if problem.code == "account_closed" { try? await auth.signOut(scope: .local) }
            throw problem
        }
        return data
    }
}
