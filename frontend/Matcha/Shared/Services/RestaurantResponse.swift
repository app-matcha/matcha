//
//  RestaurantResponse.swift
//  Matcha
//

import Foundation

nonisolated struct RestaurantResponse: Decodable, Sendable {
    struct Booking: Decodable, Sendable {
        let url: URL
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
    let matchReasons: [MatchReasonResponse]?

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
            dishes: [],
            photos: [],
            address: address ?? "",
            phone: phone ?? "",
            bookingURL: booking?.url,
            photoURLs: photos.reduce(into: []) { urls, photo in
                if let url = URL(string: photo), !urls.contains(url) { urls.append(url) }
            }
        )
    }

    private static func time(_ text: String) -> DateComponents? {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return DateComponents(hour: parts[0] % 24, minute: parts[1])
    }
}
