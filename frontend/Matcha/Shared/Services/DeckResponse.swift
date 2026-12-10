//
//  DeckResponse.swift
//  Matcha
//

nonisolated struct DeckResponse: Decodable, Sendable {
    let cards: [RestaurantResponse]
}
