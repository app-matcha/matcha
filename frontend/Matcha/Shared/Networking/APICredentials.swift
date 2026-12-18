//
//  APICredentials.swift
//  Matcha
//

/// What `APIClient` needs from auth: a bearer token, and a call when the server says the account is closed.
protocol APICredentials: AnyObject {
    /// Starts a guest session first when there is none, so a request made at launch never races the guest.
    func accessToken() async throws -> String
    func accountClosed() async
}
