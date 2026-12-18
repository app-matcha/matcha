//
//  LiveListsService.swift
//  Matcha
//

import CoreLocation
import Foundation

final class LiveListsService: ListsService {
    private let api: APIClient
    private let cache: RestaurantCache

    init(api: APIClient, cache: RestaurantCache) {
        self.api = api
        self.cache = cache
    }

    func lists() async throws -> [PlaceList] {
        let summaries = try await api.fetch(API.lists(city: "lisbon"))
        let slugs = (summaries.filter(\.featured) + summaries.filter { !$0.featured }).map(\.slug)
        var lists: [PlaceList] = []
        for detail in try await listDetails(of: slugs) {
            for item in detail.items {
                cache.remember(item.restaurant.restaurant)
            }
            lists.append(detail.list)
        }
        return lists
    }

    /// Asks for every list at once and answers in the order of `slugs`.
    private func listDetails(of slugs: [String]) async throws -> [ListDetailResponse] {
        let api = api
        return try await withThrowingTaskGroup(of: (Int, ListDetailResponse).self) { group in
            for (index, slug) in slugs.enumerated() {
                group.addTask { try await (index, api.fetch(API.list(slug: slug))) }
            }
            var details: [Int: ListDetailResponse] = [:]
            for try await (index, detail) in group {
                details[index] = detail
            }
            return slugs.indices.compactMap { details[$0] }
        }
    }

    /// The server doesn't confirm visits yet, so there are none.
    func visits(now _: Date, calendar _: Calendar) -> [Restaurant.ID: Date] {
        [:]
    }

    func shelves(near: CLLocationCoordinate2D?) async throws -> Shelves {
        let response = try await api.fetch(API.explore(near: near))
        return Shelves(hot: response.hot.map(place), new: response.new.map(place))
    }

    /// The server needs at least this many characters to search.
    static let minimumSearchLength = 2

    /// A query too short for the server finds nothing without asking.
    func search(_ text: String, near: CLLocationCoordinate2D?) async throws -> [ListPlace] {
        guard text.count >= Self.minimumSearchLength else { return [] }
        return try await api.fetch(API.search(text, near: near)).map(place)
    }

    func saved() async throws -> [ListPlace] {
        try await api.fetch(API.saved()).map(place)
    }

    private func place(_ card: RestaurantCardResponse) -> ListPlace {
        cache.remember(card.restaurant)
        return card.listPlace
    }
}
