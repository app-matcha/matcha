//
//  ListsService.swift
//  Matcha
//

import CoreLocation
import Foundation

/// Explore's shelves, lists and search. Without the backend it serves SampleData.
final class ListsService {
    struct Shelves {
        let hot: [ListPlace]
        let new: [ListPlace]
    }

    /// The fewest characters the server searches for.
    static let minimumSearchLength = 2

    private let api: APIClient
    private let usesBackend: Bool

    init(api: APIClient = .init(), usesBackend: Bool = Constants.usesBackend) {
        self.api = api
        self.usesBackend = usesBackend
    }

    /// Explore order: the featured list first.
    func lists() async throws -> [PlaceList] {
        guard usesBackend else { return SampleData.lists }
        let summaries: [ListSummaryResponse] = try await api.request(
            "GET",
            "v1/lists",
            query: [URLQueryItem(name: "city", value: "lisbon")]
        )
        var lists: [PlaceList] = []
        for summary in summaries.filter(\.featured) + summaries.filter({ !$0.featured }) {
            let detail: ListDetailResponse = try await api.request("GET", "v1/lists/\(summary.slug)")
            detail.items.forEach { RestaurantService.remember($0.restaurant.restaurant) }
            lists.append(detail.list)
        }
        return lists
    }

    /// Each confirmed visit's day, by restaurant. The server has no visits yet.
    func visits(now: Date = .now, calendar: Calendar = .current) -> [Restaurant.ID: Date] {
        guard !usesBackend else { return [:] }
        return SampleData.visitDaysAgo.compactMapValues { calendar.date(byAdding: .day, value: -$0, to: now) }
    }

    func shelves(near: CLLocationCoordinate2D?) async throws -> Shelves {
        guard usesBackend else {
            let places = SampleData.lists.flatMap(\.places)
            let pick = { (ids: [Restaurant.ID]) in ids.compactMap { id in places.first { $0.restaurantID == id } } }
            return Shelves(hot: pick(SampleData.hotRestaurantIDs), new: pick(SampleData.newRestaurantIDs))
        }
        let response: ExploreShelvesResponse = try await api.request("GET", "v1/explore", query: Self.query(near))
        return Shelves(hot: response.hot.map(Self.place), new: response.new.map(Self.place))
    }

    /// Places whose name or cuisine matches, nearest first. The server needs at least two characters.
    func search(_ text: String, near: CLLocationCoordinate2D?) async throws -> [ListPlace] {
        guard usesBackend else {
            var seen = Set<Restaurant.ID>()
            return SampleData.lists.flatMap(\.places).filter {
                ($0.name.localizedStandardContains(text) || $0.cuisine.localizedStandardContains(text))
                    && seen.insert($0.restaurantID).inserted
            }
        }
        guard text.count >= Self.minimumSearchLength else { return [] }
        let response: [RestaurantResponse] = try await api.request(
            "GET",
            "v1/search",
            query: [URLQueryItem(name: "q", value: text)] + Self.query(near)
        )
        return response.map(Self.place)
    }

    /// The user's saved places, for the map.
    func saved() async throws -> [ListPlace] {
        guard usesBackend else { return [] }
        let response: [RestaurantResponse] = try await api.request("GET", "v1/me/saved")
        return response.map(Self.place)
    }

    private static func place(_ card: RestaurantResponse) -> ListPlace {
        let restaurant = card.restaurant
        RestaurantService.remember(restaurant)
        return card.listPlace(photos: restaurant.photoURLs)
    }

    private static func query(_ near: CLLocationCoordinate2D?) -> [URLQueryItem] {
        guard let near else { return [] }
        return [
            URLQueryItem(name: "lat", value: String(near.latitude)),
            URLQueryItem(name: "lng", value: String(near.longitude))
        ]
    }
}
