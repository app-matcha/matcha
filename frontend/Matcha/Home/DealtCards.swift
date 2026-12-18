//
//  DealtCards.swift
//  Matcha
//

import Foundation

/// The cards left in the deck and where each one dealt since the last load came from, so a swipe can tell the server
/// which deal and position it answered. A card the server deals again is dropped.
struct DealtCards {
    /// The first card is the top of the deck.
    private(set) var cards: [Restaurant] = []

    /// True while the server may have more cards than it dealt.
    private(set) var hasMore = false
    private var origins: [Restaurant.ID: Origin] = [:]

    var isEmpty: Bool { cards.isEmpty }
    var top: Restaurant? { cards.first }

    mutating func removeAll() {
        cards = []
        origins = [:]
        hasMore = false
    }

    /// Adds the cards of `deck` that were not dealt before to the bottom of the deck.
    mutating func deal(_ deck: Deck) {
        var added = false
        for (position, restaurant) in deck.restaurants.enumerated() where origins[restaurant.id] == nil {
            origins[restaurant.id] = Origin(deckID: deck.id, position: position)
            cards.append(restaurant)
            added = true
        }
        // NOTE: a batch with nothing new means the server keeps dealing swipes it has not recorded; asking again
        // would loop.
        hasMore = deck.hasMore && added
    }

    /// Takes the top card off the deck.
    mutating func removeTop() -> Restaurant {
        cards.removeFirst()
    }

    /// Puts a card that was swiped back on top.
    mutating func restore(_ restaurant: Restaurant) {
        cards.insert(restaurant, at: 0)
    }

    func origin(of id: Restaurant.ID) -> Origin? {
        origins[id]
    }

    struct Origin {
        let deckID: UUID?
        let position: Int
    }
}
