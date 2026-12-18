//
//  LiveInteractionsService.swift
//  Matcha
//

import Foundation

final class LiveInteractionsService: InteractionsService {
    private let api: APIClient

    init(api: APIClient) {
        self.api = api
    }

    func record(_ swipe: SwipeRecord) async throws {
        try await api.send(API.record([swipe]))
    }

    func undo(swipeID: UUID) async throws {
        try await api.send(API.undoSwipe(id: swipeID))
    }

    func reject(_ id: Restaurant.ID) async throws {
        try await api.send(API.reject(id))
    }

    func save(_ id: Restaurant.ID) async throws {
        try await api.send(API.save(id))
    }

    func unsave(_ id: Restaurant.ID) async throws {
        try await api.send(API.unsave(id))
    }
}
