//
//  DeckResponse.swift
//  Matcha
//

import Foundation

nonisolated struct DeckResponse: Decodable, Sendable {
    let deckId: UUID
    let cards: [RestaurantCardResponse]
}
