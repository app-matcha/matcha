//
//  SwipeRecord.swift
//  Matcha
//

import Foundation

nonisolated struct SwipeRecord: Encodable, Equatable, Sendable {
    let id: UUID
    let restaurantId: Restaurant.ID
    let deckId: UUID?
    let position: Int?
    let action: SwipeAction
    let clientTs: Date
}
