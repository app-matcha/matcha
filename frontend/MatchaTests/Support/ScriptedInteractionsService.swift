//
//  ScriptedInteractionsService.swift
//  MatchaTests
//

import Foundation

@testable import Matcha

/// Records what reaches the server, and fails the attempts a test scripts first.
@MainActor
final class ScriptedInteractionsService: InteractionsService {
    /// Thrown by the next attempts, one per attempt, before any succeeds.
    var failures: [any Error] = []
    private(set) var attempts: [Interaction] = []
    private(set) var sent: [Interaction] = []

    func record(_ swipe: SwipeRecord) throws {
        try handle(.swipe(swipe))
    }

    func undo(swipeID: UUID) throws {
        try handle(.undoSwipe(swipeID))
    }

    func reject(_ id: Restaurant.ID) throws {
        try handle(.reject(id))
    }

    func save(_ id: Restaurant.ID) throws {
        try handle(.save(id))
    }

    func unsave(_ id: Restaurant.ID) throws {
        try handle(.unsave(id))
    }

    private func handle(_ interaction: Interaction) throws {
        attempts.append(interaction)
        if !failures.isEmpty {
            throw failures.removeFirst()
        }
        sent.append(interaction)
    }
}
