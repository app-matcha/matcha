//
//  InteractionsService.swift
//  Matcha
//

import Foundation

final class InteractionsService {
    private struct Batch: Encodable {
        let swipes: [SwipeRecord]
    }

    private let api: APIClient
    private let usesBackend: Bool

    init(api: APIClient = .init(), usesBackend: Bool = Constants.usesBackend) {
        self.api = api
        self.usesBackend = usesBackend
    }

    func record(_ swipe: SwipeRecord) async throws {
        guard usesBackend else { return }
        try await api.request("POST", "v1/swipes", body: Batch(swipes: [swipe]))
    }

    func undo(swipeID: UUID) async throws {
        guard usesBackend else { return }
        try await api.request("DELETE", "v1/swipes/\(swipeID.uuidString.lowercased())")
    }

    /// Hides the place from future decks and counts against places like it.
    func reject(_ id: Restaurant.ID) async throws {
        guard usesBackend else { return }
        try await api.request("POST", "v1/recommendations/\(id)/reject")
    }

    func save(_ id: Restaurant.ID) async throws {
        guard usesBackend else { return }
        try await api.request("PUT", "v1/me/saved/\(id)")
    }

    func unsave(_ id: Restaurant.ID) async throws {
        guard usesBackend else { return }
        try await api.request("DELETE", "v1/me/saved/\(id)")
    }
}
