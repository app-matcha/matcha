//
//  MeUpdate.swift
//  Matcha
//

/// The body of `PATCH v1/me`; a field left nil stays as it is.
nonisolated struct MeUpdate: Encodable, Sendable {
    var name: String?
    var username: String?
}
