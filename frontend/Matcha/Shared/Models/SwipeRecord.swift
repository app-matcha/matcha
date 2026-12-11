//
//  SwipeRecord.swift
//  Matcha
//

import Foundation

nonisolated struct SwipeRecord: Encodable, Sendable {
    let id: UUID
    let restaurantId: Restaurant.ID
    let deckId: UUID?
    let position: Int?
    let action: String
    let clientTs: Date
}
