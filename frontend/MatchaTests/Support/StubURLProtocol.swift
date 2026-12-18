//
//  StubURLProtocol.swift
//  MatchaTests
//

import Foundation
import Synchronization

/// Routes each request of a `StubServer.session()` to the server registered for its host.
final class StubURLProtocol: URLProtocol {
    // NOTE: the URL loading system creates protocol instances itself, so the servers can only be found through
    // the type; each test's server registers under a host of its own.
    private static let servers = Mutex<[String: StubServer]>([:])

    static func register(_ server: StubServer) {
        servers.withLock { $0[server.host] = server }
    }

    static func unregister(_ host: String) {
        servers.withLock { $0[host] = nil }
    }

    override static func canInit(with _: URLRequest) -> Bool {
        true
    }

    override static func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let url = request.url, let host = url.host(),
            let server = Self.servers.withLock({ $0[host] })
        else {
            client?.urlProtocol(self, didFailWithError: URLError(.cannotFindHost))
            return
        }
        switch server.answer(request) {
        case .response(let status, let body, let contentType):
            let headers = contentType.map { ["Content-Type": $0] } ?? [:]
            guard let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: headers)
            else {
                client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
                return
            }
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
        case .failure(let code):
            client?.urlProtocol(self, didFailWithError: URLError(code))
        }
    }

    override func stopLoading() {
        // Every answer is sent at once in startLoading, so there is nothing to stop.
    }
}
