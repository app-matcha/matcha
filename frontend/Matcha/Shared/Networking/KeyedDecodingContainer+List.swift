//
//  KeyedDecodingContainer+List.swift
//  Matcha
//

extension KeyedDecodingContainer {
    /// The list under `key`, or an empty list when the response leaves it out. The contract requires these
    /// lists, but a server deployed before that change omits the empty ones, and the app must keep working
    /// against it. A value of the wrong type still fails.
    nonisolated func decodeList<Element: Decodable>(_ type: [Element].Type, forKey key: Key) throws -> [Element] {
        try decodeIfPresent(type, forKey: key) ?? []
    }
}
