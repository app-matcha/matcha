//
//  StubServer.swift
//  MatchaTests
//

import Foundation
import Synchronization

/// A backend that answers from canned responses, so the live services run without a network. Each server has a
/// host of its own, so tests that run in parallel never see each other's requests.
final class StubServer: Sendable {
    let host = "\(UUID().uuidString.lowercased()).matcha.test"
    private let routes = Mutex<[String: [Outcome]]>([:])
    private let received = Mutex<[Request]>([])

    var baseURL: URL {
        URL(string: "https://\(host)") ?? URL(filePath: "/")
    }

    var routesCalled: [String] {
        received.withLock { $0.map(\.route) }
    }

    init() {
        StubURLProtocol.register(self)
    }

    /// A session whose requests this server answers.
    func session() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    /// Answers `route`, such as "GET /v1/deck", with `json`. Responses queued for a route are used in order, and the
    /// last one keeps answering.
    func respond(_ route: String, json: String, status: Int = 200) {
        add(route, .response(status: status, body: Data(json.utf8), contentType: "application/json"))
    }

    func respond(_ route: String, status: Int, body: String, contentType: String) {
        add(route, .response(status: status, body: Data(body.utf8), contentType: contentType))
    }

    /// Answers `route` with an RFC 9457 problem.
    func problem(_ route: String, status: Int, code: String? = nil) {
        let code = code.map { #","code":"\#($0)""# } ?? ""
        add(
            route,
            .response(
                status: status,
                body: Data(#"{"title":"Problem","status":\#(status)\#(code)}"#.utf8),
                contentType: "application/problem+json"
            )
        )
    }

    /// Fails `route` before any response, as a lost connection does.
    func fail(_ route: String, with code: URLError.Code) {
        add(route, .failure(code))
    }

    func requests(_ route: String) -> [Request] {
        received.withLock { $0.filter { $0.route == route } }
    }

    func answer(_ request: URLRequest) -> Outcome {
        let recorded = Request(request)
        received.withLock { $0.append(recorded) }
        let outcome = routes.withLock { routes -> Outcome? in
            guard var queue = routes[recorded.route], let first = queue.first else { return nil }
            if queue.count > 1 {
                queue.removeFirst()
                routes[recorded.route] = queue
            }
            return first
        }
        return outcome ?? .response(status: 501, body: Data(), contentType: nil)
    }

    private func add(_ route: String, _ outcome: Outcome) {
        routes.withLock { $0[route, default: []].append(outcome) }
    }

    enum Outcome: Sendable {
        case response(status: Int, body: Data, contentType: String?)
        case failure(URLError.Code)
    }

    /// A request as the server received it.
    struct Request: Sendable {
        let route: String
        let query: [String: String]
        let authorization: String?
        let body: Data

        init(_ request: URLRequest) {
            let url = request.url ?? URL(filePath: "/")
            route = "\(request.httpMethod ?? "GET") \(url.path())"
            let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
            query = Dictionary(items.map { ($0.name, $0.value ?? "") }) { _, last in last }
            authorization = request.value(forHTTPHeaderField: "Authorization")
            body = request.httpBody ?? request.httpBodyStream.map(Self.read) ?? Data()
        }

        /// The JSON body as a dictionary, or an empty one when there is none.
        func json() throws -> [String: Any] {
            guard !body.isEmpty else { return [:] }
            return try JSONSerialization.jsonObject(with: body) as? [String: Any] ?? [:]
        }

        // NOTE: URLSession hands a protocol the body as a stream, even when the request set httpBody.
        private static func read(_ stream: InputStream) -> Data {
            stream.open()
            defer { stream.close() }
            var data = Data()
            var buffer = [UInt8](repeating: 0, count: 4_096)
            while stream.hasBytesAvailable {
                let count = stream.read(&buffer, maxLength: buffer.count)
                guard count > 0 else { break }
                data.append(buffer, count: count)
            }
            return data
        }
    }

    deinit {
        StubURLProtocol.unregister(host)
    }
}
