//
//  SwipeBatch.swift
//  Matcha
//

/// The body of `POST v1/swipes`.
nonisolated struct SwipeBatch: Encodable, Sendable {
    let swipes: [SwipeRecord]
}
