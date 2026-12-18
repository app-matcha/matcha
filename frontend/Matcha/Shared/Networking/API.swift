//
//  API.swift
//  Matcha
//

import CoreLocation
import Foundation

/// The backend routes the app calls, as `contracts/openapi.yaml` defines them.
nonisolated enum API {
    static func deck(areaID: Area.ID, near: CLLocationCoordinate2D?, limit: Int) -> Endpoint<DeckResponse> {
        let place = near.map(coordinate) ?? [URLQueryItem(name: "area_id", value: areaID)]
        return Endpoint(method: .get, path: "v1/deck", query: place + [URLQueryItem(name: "limit", value: "\(limit)")])
    }

    static func restaurant(id: Restaurant.ID) -> Endpoint<RestaurantDetailResponse> {
        Endpoint(method: .get, path: "v1/restaurants/\(id)")
    }

    static func areas(near: CLLocationCoordinate2D?) -> Endpoint<[AreaResponse]> {
        Endpoint(method: .get, path: "v1/areas", query: near.map(coordinate) ?? [])
    }

    static func explore(near: CLLocationCoordinate2D?) -> Endpoint<ExploreShelvesResponse> {
        Endpoint(method: .get, path: "v1/explore", query: near.map(coordinate) ?? [])
    }

    static func search(_ text: String, near: CLLocationCoordinate2D?) -> Endpoint<[RestaurantCardResponse]> {
        Endpoint(
            method: .get,
            path: "v1/search",
            query: [URLQueryItem(name: "q", value: text)] + (near.map(coordinate) ?? [])
        )
    }

    static func lists(city: String) -> Endpoint<[ListSummaryResponse]> {
        Endpoint(method: .get, path: "v1/lists", query: [URLQueryItem(name: "city", value: city)])
    }

    static func list(slug: String) -> Endpoint<ListDetailResponse> {
        Endpoint(method: .get, path: "v1/lists/\(slug)")
    }

    static func saved() -> Endpoint<[RestaurantCardResponse]> {
        Endpoint(method: .get, path: "v1/me/saved")
    }

    static func save(_ id: Restaurant.ID) -> Endpoint<NoContent> {
        Endpoint(method: .put, path: "v1/me/saved/\(id)")
    }

    static func unsave(_ id: Restaurant.ID) -> Endpoint<NoContent> {
        Endpoint(method: .delete, path: "v1/me/saved/\(id)")
    }

    static func record(_ swipes: [SwipeRecord]) -> Endpoint<NoContent> {
        Endpoint(method: .post, path: "v1/swipes", body: SwipeBatch(swipes: swipes))
    }

    static func undoSwipe(id: UUID) -> Endpoint<NoContent> {
        Endpoint(method: .delete, path: "v1/swipes/\(id.uuidString.lowercased())")
    }

    /// Hides the place from future decks and counts against places like it.
    static func reject(_ id: Restaurant.ID) -> Endpoint<NoContent> {
        Endpoint(method: .post, path: "v1/recommendations/\(id)/reject")
    }

    static func me() -> Endpoint<MeResponse> {
        Endpoint(method: .get, path: "v1/me")
    }

    static func updateMe(_ changes: MeUpdate) -> Endpoint<MeResponse> {
        Endpoint(method: .patch, path: "v1/me", body: changes)
    }

    static func preferences() -> Endpoint<Preferences> {
        Endpoint(method: .get, path: "v1/me/preferences")
    }

    /// The API replaces every preference at once.
    static func replacePreferences(_ preferences: Preferences) -> Endpoint<NoContent> {
        Endpoint(method: .put, path: "v1/me/preferences", body: preferences)
    }

    /// Moves the guest's likes, saves and preferences to the account just signed into.
    static func claimGuest(token: String) -> Endpoint<NoContent> {
        Endpoint(method: .post, path: "v1/me/claim-guest", body: GuestClaim(guestToken: token))
    }

    static func deleteAccount(appleAuthorizationCode: String?) -> Endpoint<NoContent> {
        Endpoint(
            method: .delete,
            path: "v1/me",
            body: AccountDeletion(appleAuthorizationCode: appleAuthorizationCode)
        )
    }

    private static func coordinate(_ location: CLLocationCoordinate2D) -> [URLQueryItem] {
        [
            URLQueryItem(name: "lat", value: "\(location.latitude)"),
            URLQueryItem(name: "lng", value: "\(location.longitude)"),
        ]
    }
}
