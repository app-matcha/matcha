//
//  InteractionsService.swift
//  Matcha
//

import Foundation

/// The writes behind swipes and saves. Callers go through `InteractionQueue`, which sends them in order and retries.
protocol InteractionsService: AnyObject {
    func record(_ swipe: SwipeRecord) async throws
    func undo(swipeID: UUID) async throws
    /// Hides the place from future decks and counts against places like it.
    func reject(_ id: Restaurant.ID) async throws
    func save(_ id: Restaurant.ID) async throws
    func unsave(_ id: Restaurant.ID) async throws
}
