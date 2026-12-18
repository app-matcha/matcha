//
//  APIClient.swift
//  Matcha
//

import Foundation
import OSLog

/// Sends `Endpoint`s to the backend with the session's bearer token, and turns an error answer into an `APIProblem`.
struct APIClient {
    let baseURL: URL
    let session: URLSession
    let credentials: any APICredentials

    private let decoder = JSONCoding.decoder()
    private let encoder = JSONCoding.encoder()

    init(baseURL: URL, session: URLSession, credentials: any APICredentials) {
        self.baseURL = baseURL
        self.session = session
        self.credentials = credentials
    }

    func fetch<Response>(_ endpoint: Endpoint<Response>) async throws -> Response {
        try decoder.decode(Response.self, from: await data(for: endpoint))
    }

    func send(_ endpoint: Endpoint<NoContent>) async throws {
        _ = try await data(for: endpoint)
    }

    private func data<Response>(for endpoint: Endpoint<Response>) async throws -> Data {
        var url = baseURL.appending(path: endpoint.path)
        if !endpoint.query.isEmpty {
            url.append(queryItems: endpoint.query)
        }
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        let token = try await credentials.accessToken()
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json, application/problem+json", forHTTPHeaderField: "Accept")
        if let body = endpoint.body {
            request.httpBody = try encoder.encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard (200..<300).contains(response.statusCode) else {
            let problem = try problem(in: data, of: response)
            if problem.code == .accountClosed {
                await credentials.accountClosed()
            }
            throw problem
        }
        return data
    }

    /// The problem the body describes. A body that isn't JSON, such as a proxy's error page, gives one made from
    /// the status alone.
    private func problem(in data: Data, of response: HTTPURLResponse) throws -> APIProblem {
        guard response.value(forHTTPHeaderField: "Content-Type")?.contains("json") == true else {
            return APIProblem(status: response.statusCode)
        }
        return try decoder.decode(APIProblem.self, from: data)
    }
}
