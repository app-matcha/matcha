//
//  Endpoint.swift
//  Matcha
//

import Foundation

/// One route of `contracts/openapi.yaml`, typed by what it answers. `API` lists the routes the app calls.
nonisolated struct Endpoint<Response: Decodable & Sendable>: Sendable {
    let method: HTTPMethod
    let path: String
    var query: [URLQueryItem] = []
    var body: (any Encodable & Sendable)?
}
