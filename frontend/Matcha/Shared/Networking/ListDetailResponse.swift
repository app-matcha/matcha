//
//  ListDetailResponse.swift
//  Matcha
//

import Foundation

nonisolated struct ListDetailResponse: Decodable, Sendable {
    let slug: String
    let title: String
    let lede: String?
    let kind: PlaceList.Kind
    let coverPhotoUrl: URL?
    let endsAt: Date?
    let badge: String?
    let closing: String?
    let items: [Item]

    @MainActor var list: PlaceList {
        PlaceList(
            id: slug,
            title: title,
            kind: kind,
            lede: lede ?? "",
            closing: closing ?? "",
            cover: coverPhotoUrl,
            badge: ListBadge.named(badge),
            endsAt: endsAt,
            places: items.sorted { $0.position < $1.position }.map(\.place)
        )
    }

    struct Item: Decodable, Sendable {
        let position: Int
        let tag: String?
        let blurb: String
        let order: String?
        let layout: ListPlace.Layout
        let photoUrls: [URL]
        let restaurant: RestaurantCardResponse
    }
}

nonisolated private extension ListDetailResponse.Item {
    var place: ListPlace {
        let card = restaurant.listPlace
        return ListPlace(
            restaurantID: card.restaurantID,
            name: card.name,
            cuisine: card.cuisine,
            priceLevel: card.priceLevel,
            latitude: card.latitude,
            longitude: card.longitude,
            tag: tag,
            layout: layout,
            blurb: blurb,
            order: order,
            photos: photoUrls.isEmpty ? card.photos : photoUrls
        )
    }
}
