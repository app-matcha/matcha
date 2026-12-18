//
//  Shelves.swift
//  Matcha
//

/// Explore's two shelves of places.
nonisolated struct Shelves: Sendable {
    let hot: [ListPlace]
    let new: [ListPlace]
}
