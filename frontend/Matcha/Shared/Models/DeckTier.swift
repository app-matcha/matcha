//
//  DeckTier.swift
//  Matcha
//

import Foundation

/// Why the deck reached a card. `further` is past the area or the 2 km around the user, and `secondLook` is a place
/// they skipped before, shown again because nothing new was left.
nonisolated enum DeckTier: String, Sendable {
    case nearby
    case further
    case secondLook = "second_look"
}
