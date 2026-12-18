//
//  FakeCredentials.swift
//  MatchaTests
//

@testable import Matcha

@MainActor
final class FakeCredentials: APICredentials {
    var token = "token"
    var error: (any Error)?
    private(set) var closedCount = 0

    func accessToken() throws -> String {
        if let error { throw error }
        return token
    }

    func accountClosed() {
        closedCount += 1
    }
}

extension APIClient {
    /// A client of `server` that signs its requests with `credentials`.
    @MainActor
    static func stub(_ server: StubServer, credentials: FakeCredentials = FakeCredentials()) -> APIClient {
        APIClient(baseURL: server.baseURL, session: server.session(), credentials: credentials)
    }
}
