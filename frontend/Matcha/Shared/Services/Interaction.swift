//
//  Interaction.swift
//  Matcha
//

import Foundation

/// One write `InteractionQueue` sends.
nonisolated enum Interaction: Equatable, Sendable {
    case swipe(SwipeRecord)
    case undoSwipe(UUID)
    case reject(Restaurant.ID)
    case save(Restaurant.ID)
    case unsave(Restaurant.ID)
}
