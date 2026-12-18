//
//  ListResponse.swift
//  Matcha
//

import Foundation

nonisolated struct ExploreShelvesResponse: Decodable, Sendable {
    let hot: [RestaurantResponse]
    let new: [RestaurantResponse]
}

nonisolated struct ListSummaryResponse: Decodable, Sendable {
    let slug: String
    let featured: Bool
}

nonisolated struct ListDetailResponse: Decodable, Sendable {
    struct Item: Decodable, Sendable {
        let position: Int
        let tag: String?
        let blurb: String
        let order: String?
        let layout: String
        let photoUrls: [String]
        let restaurant: RestaurantResponse
    }

    let slug: String
    let title: String
    let lede: String?
    let kind: String
    let coverPhotoUrl: String?
    let endsAt: String?
    let badge: String?
    let closing: String?
    let items: [Item]

    @MainActor var list: PlaceList {
        PlaceList(
            id: slug,
            title: title,
            kind: kind == "ranked" ? .ranked : .tagged,
            lede: lede ?? "",
            closing: closing ?? "",
            cover: coverPhotoUrl.flatMap(URL.init(string:)),
            badge: ListBadge.named(badge),
            endsAt: endsAt.flatMap { try? Date($0, strategy: .iso8601) },
            places: items.sorted { $0.position < $1.position }.map(\.place)
        )
    }
}

nonisolated private extension ListDetailResponse.Item {
    var place: ListPlace {
        let card = restaurant.listPlace
        let photos = photoUrls.compactMap(URL.init(string:))
        return ListPlace(
            restaurantID: card.restaurantID,
            name: card.name,
            cuisine: card.cuisine,
            priceLevel: card.priceLevel,
            latitude: card.latitude,
            longitude: card.longitude,
            tag: tag,
            layout: ListPlace.Layout(rawValue: layout) ?? .inset,
            blurb: blurb,
            order: order,
            photos: photos.isEmpty ? card.photos : photos
        )
    }
}
