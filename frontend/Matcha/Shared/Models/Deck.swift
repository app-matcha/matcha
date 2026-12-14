//
//  Deck.swift
//  Matcha
//

import Foundation

nonisolated struct Deck: Sendable {
    var id: UUID?
    let restaurants: [Restaurant]
    let isOffline: Bool
    /// False when these cards are all the deck has for now.
    var hasMore = false
}
