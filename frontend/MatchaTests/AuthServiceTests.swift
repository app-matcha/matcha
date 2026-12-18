//
//  AuthServiceTests.swift
//  MatchaTests
//

import Auth
import Foundation
import Synchronization
import Testing

@testable import Matcha

@MainActor
struct AuthServiceTests {
    private let server = Server()
    private let backend = StubServer()
    private let service: AuthService
    private let client: AuthClient

    init() throws {
        let url = try #require(URL(string: "https://matcha.test/auth/v1"))
        client = AuthClient(
            url: url,
            localStorage: MemoryStorage(),
            fetch: { [server] in server.respond(to: $0) },
            autoRefreshToken: false
        )
        service = AuthService(client: client, backendURL: backend.baseURL, urlSession: backend.session())
    }

    @Test(arguments: ["bad_jwt", "session_not_found", "user_not_found"])
    func rejectedSessionStartsANewGuestAndRetriesOnce(code: String) async throws {
        server.queue("PUT user", Server.error(403, code))

        let request = try await service.sendCode(to: "joana@mail.pt")

        #expect(request.linksGuest)
        #expect(server.count("POST signup") == 2)
        #expect(server.count("PUT user") == 2)
        #expect(server.count("POST otp") == 0)
    }

    @Test func takenEmailSignsIntoThatAccountInstead() async throws {
        server.queue("PUT user", Server.error(422, "email_exists"))

        let request = try await service.sendCode(to: "joana@mail.pt")

        #expect(!request.linksGuest)
        #expect(server.count("POST otp") == 1)
        let data = try #require(server.lastBody("POST otp"))
        let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(body["create_user"] as? Bool == false)
    }

    @Test func guestLinksTheEmail() async throws {
        let request = try await service.sendCode(to: "joana@mail.pt")

        #expect(request == EmailCodeRequest(email: "joana@mail.pt", linksGuest: true))
        #expect(server.count("POST otp") == 0)
    }

    @Test func signedInPersonGetsASignInCode() async throws {
        try await client.verifyOTP(email: "joana@mail.pt", token: "482917", type: .email)

        let request = try await service.sendCode(to: "joana@mail.pt")

        #expect(request == EmailCodeRequest(email: "joana@mail.pt", linksGuest: false))
        #expect(server.count("PUT user") == 0)
        #expect(server.count("POST signup") == 0)
        #expect(server.count("POST otp") == 1)
    }

    @Test func simultaneousRequestsShareOneGuest() async throws {
        async let first = service.accessToken()
        async let second = service.accessToken()

        _ = try await (first, second)

        #expect(server.count("POST signup") == 1)
    }

    @Test func signingInHandsTheGuestsHistoryToTheAccount() async throws {
        backend.respond("POST /v1/me/claim-guest", json: "", status: 204)
        let request = try await signInCodeForAGuest()

        try await service.verifyCode("482917", for: request)

        let claim = try #require(backend.requests("POST /v1/me/claim-guest").first)
        #expect(try claim.json()["guest_token"] as? String == "token")
    }

    @Test func failedClaimIsReported() async throws {
        backend.problem("POST /v1/me/claim-guest", status: 500)
        let request = try await signInCodeForAGuest()

        let error = try await #require(throws: GuestClaimError.self) {
            try await service.verifyCode("482917", for: request)
        }

        #expect((error.underlying as? APIProblem)?.status == 500)
        #expect(server.count("POST verify") == 1)
    }

    /// A guest asks for a code to an email that already has an account, so signing in leaves the guest behind.
    private func signInCodeForAGuest() async throws -> EmailCodeRequest {
        server.queue("PUT user", Server.error(422, "email_exists"))
        let request = try await service.sendCode(to: "joana@mail.pt")
        #expect(!request.linksGuest)
        return request
    }
}

extension AuthServiceTests {
    /// A canned Supabase Auth: `signup` makes a guest, `verify` a signed-in person; anything queued answers first.
    final class Server: Sendable {
        private let queued = Mutex<[String: [(Int, Data)]]>([:])
        private let requests = Mutex<[(route: String, body: Data?)]>([])

        func queue(_ route: String, _ response: (Int, Data)) {
            queued.withLock { $0[route, default: []].append(response) }
        }

        func count(_ route: String) -> Int {
            requests.withLock { $0.filter { $0.route == route }.count }
        }

        /// The body of the last request to `route`, or nil when it was never called or had no body.
        func lastBody(_ route: String) -> Data? {
            requests.withLock { $0.last { $0.route == route }?.body }
        }

        func respond(to request: URLRequest) -> (Data, URLResponse) {
            let url = request.url ?? URL(filePath: "/")
            let route = "\(request.httpMethod ?? "GET") \(url.lastPathComponent)"
            requests.withLock { $0.append((route, request.httpBody)) }
            let (status, data) =
                queued.withLock { queued in
                    queued[route]?.isEmpty == false ? queued[route]?.removeFirst() : nil
                } ?? Self.answer(route)
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)
            return (data, response ?? URLResponse())
        }

        static func error(_ status: Int, _ code: String) -> (Int, Data) {
            (status, Data(#"{"error_code":"\#(code)","msg":"\#(code)"}"#.utf8))
        }

        private static func answer(_ route: String) -> (Int, Data) {
            switch route {
            case "POST signup": (200, session(isAnonymous: true))
            case "POST verify": (200, session(isAnonymous: false))
            case "PUT user": (200, Data(user(isAnonymous: false).utf8))
            case "POST logout": (204, Data())
            default: (200, Data("{}".utf8))
            }
        }

        private static func session(isAnonymous: Bool) -> Data {
            let expiresAt = Int(Date.now.timeIntervalSince1970) + 3_600
            return Data(
                """
                {"access_token":"token","token_type":"bearer","expires_in":3600,"expires_at":\(expiresAt),\
                "refresh_token":"refresh","user":\(user(isAnonymous: isAnonymous))}
                """
                .utf8)
        }

        private static func user(isAnonymous: Bool) -> String {
            """
            {"id":"\(UUID().uuidString)","aud":"authenticated","app_metadata":{},"user_metadata":{},\
            "created_at":"2026-01-01T00:00:00Z","updated_at":"2026-01-01T00:00:00Z","is_anonymous":\(isAnonymous)}
            """
        }
    }

    final class MemoryStorage: AuthLocalStorage {
        private let values = Mutex<[String: Data]>([:])

        func store(key: String, value: Data) { values.withLock { $0[key] = value } }
        func retrieve(key: String) -> Data? { values.withLock { $0[key] } }
        func remove(key: String) { values.withLock { $0[key] = nil } }
    }
}
