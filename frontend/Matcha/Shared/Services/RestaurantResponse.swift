//
//  RestaurantResponse.swift
//  Matcha
//

import Foundation

nonisolated struct RestaurantResponse: Decodable, Sendable {
    struct Booking: Decodable, Sendable {
        let provider: String
        let url: URL
    }

    struct Hours: Decodable, Sendable {
        let weekday: Int
        let opens: String
        let closes: String
    }

    struct DishResponse: Decodable, Sendable {
        let name: String
        let photoUrl: String?
    }

    let id: String
    let name: String
    let cuisineLine: String?
    let priceLevel: Int?
    let area: String?
    let distanceM: Int?
    let closesAt: String?
    let tasteFit: Int?
    let isTopRated: Bool?
    let heroPhotoUrl: String?
    let photoUrls: [String]?
    let address: String?
    let phone: String?
    let booking: Booking?
    let priceRange: String?
    let hours: [Hours]?
    let dishes: [DishResponse]?
    let menuUrl: String?
    let menuPhotoUrls: [String]?
    let matchReasons: [MatchReasonResponse]?
    let tier: String?

    var restaurant: Restaurant {
        let cuisine = cuisineLine ?? ""
        let firstCuisine = cuisine.split(separator: " · ").first.map { $0.lowercased() } ?? ""
        let photos = ([heroPhotoUrl].compactMap(\.self) + (photoUrls ?? []))
        return Restaurant(
            id: id,
            name: name,
            category: FoodCategory(rawValue: firstCuisine),
            cuisine: LocalizedStringResource(stringLiteral: cuisine),
            priceLevel: priceLevel ?? 1,
            neighbourhood: area ?? "",
            rating: nil,
            reviewCount: nil,
            distance: distanceM.map { Measurement(value: Double($0), unit: UnitLength.meters) },
            closesAt: closesAt.flatMap(Self.time),
            tasteFit: tasteFit,
            isTopRated: isTopRated ?? false,
            highlight: nil,
            summary: nil,
            matchReasons: (matchReasons ?? []).enumerated().compactMap { $1.reason(id: $0) },
            dishes: (dishes ?? []).enumerated().map { index, dish in
                Dish(
                    id: "\(index)",
                    name: LocalizedStringResource(stringLiteral: dish.name),
                    photoURL: dish.photoUrl.flatMap(URL.init(string:))
                )
            },
            photos: [],
            address: address ?? "",
            phone: phone ?? "",
            booking: booking.map { Restaurant.Booking(provider: $0.provider, url: $0.url) },
            photoURLs: photos.reduce(into: []) { urls, photo in
                if let url = URL(string: photo), !urls.contains(url) { urls.append(url) }
            },
            priceRange: priceRange,
            hours: (hours ?? []).compactMap { hours in
                guard let opens = Self.minutes(hours.opens), let closes = Self.minutes(hours.closes) else { return nil }
                return OpeningInterval(weekday: hours.weekday, opens: opens, closes: closes)
            },
            menuURL: menuUrl.flatMap(URL.init(string:)),
            menuPhotoURLs: (menuPhotoUrls ?? []).compactMap(URL.init(string:)),
            deckTier: tier.flatMap(DeckTier.init(rawValue:)) ?? .nearby
        )
    }

    private static func minutes(_ text: String) -> Int? {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return parts[0] * 60 + parts[1]
    }

    private static func time(_ text: String) -> DateComponents? {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return DateComponents(hour: parts[0] % 24, minute: parts[1])
    }
}
