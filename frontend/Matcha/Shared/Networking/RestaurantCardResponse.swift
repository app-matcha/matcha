//
//  RestaurantCardResponse.swift
//  Matcha
//

import Foundation

/// A `RestaurantCard`: a place as the deck, Explore, search and Saved list it.
nonisolated struct RestaurantCardResponse: Decodable, Sendable {
    let id: String
    let name: String
    let cuisineLine: String?
    let priceLevel: Int?
    let area: String?
    let distanceM: Int?
    let closesAt: LocalTime?
    let tasteFit: Int?
    let heroPhotoUrl: URL?
    let photoUrls: [URL]
    let matchReasons: [MatchReasonResponse]
    let location: Point?

    /// The place as Explore's shelves, map and search show it.
    var listPlace: ListPlace {
        listPlace(photos: photoURLs)
    }

    /// The hero photo first, then the others, each once.
    var photoURLs: [URL] {
        ([heroPhotoUrl].compactMap(\.self) + photoUrls)
            .reduce(into: []) { urls, url in
                if !urls.contains(url) { urls.append(url) }
            }
    }

    var restaurant: Restaurant {
        restaurant(detail: nil)
    }

    func listPlace(photos: [URL]) -> ListPlace {
        ListPlace(
            restaurantID: id,
            name: name,
            cuisine: cuisineLine ?? "",
            priceLevel: priceLevel,
            latitude: location?.lat,
            longitude: location?.lng,
            tag: nil,
            layout: .inset,
            blurb: "",
            order: nil,
            photos: photos
        )
    }

    /// The place with the fields only its page has, when `detail` carries them.
    func restaurant(detail: RestaurantDetailResponse?) -> Restaurant {
        let cuisine = cuisineLine ?? ""
        let firstCuisine = cuisine.split(separator: " · ").first.map { $0.lowercased() } ?? ""
        return Restaurant(
            id: id,
            name: name,
            category: FoodCategory(rawValue: firstCuisine),
            cuisine: LocalizedStringResource(stringLiteral: cuisine),
            priceLevel: priceLevel ?? 0,
            neighbourhood: area ?? "",
            rating: nil,
            reviewCount: nil,
            distance: distanceM.map { Measurement(value: Double($0), unit: UnitLength.meters) },
            closesAt: closesAt?.components,
            tasteFit: tasteFit,
            highlight: nil,
            summary: nil,
            matchReasons: matchReasons.enumerated().compactMap { $1.reason(id: $0) },
            dishes: detail?.dishList ?? [],
            photos: [],
            address: detail?.address ?? "",
            phone: detail?.phone ?? "",
            booking: detail?.booking.map { Restaurant.Booking(provider: $0.provider, url: $0.url) },
            photoURLs: photoURLs,
            priceRange: detail?.priceRange,
            hours: detail?.openingIntervals ?? [],
            menuURL: detail?.menuUrl,
            menuPhotoURLs: detail?.menuPhotoUrls ?? []
        )
    }

    struct Point: Decodable, Sendable {
        let lat: Double
        let lng: Double
    }
}
