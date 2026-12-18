//
//  RestaurantDetailResponse.swift
//  Matcha
//

import Foundation

/// A `RestaurantDetail`: every field of the card, plus what only the restaurant's page shows.
nonisolated struct RestaurantDetailResponse: Decodable, Sendable {
    let card: RestaurantCardResponse
    let address: String?
    let phone: String?
    let booking: Booking?
    let priceRange: String?
    let hours: [Hours]
    let dishes: [DishResponse]
    let menuUrl: URL?
    let menuPhotoUrls: [URL]

    var restaurant: Restaurant {
        card.restaurant(detail: self)
    }

    var dishList: [Dish] {
        dishes.enumerated()
            .map { index, dish in
                Dish(id: "\(index)", name: LocalizedStringResource(stringLiteral: dish.name), photoURL: dish.photoUrl)
            }
    }

    var openingIntervals: [OpeningInterval] {
        hours.map { OpeningInterval(weekday: $0.weekday, opens: $0.opens.minutes, closes: $0.closes.minutes) }
    }

    init(from decoder: any Decoder) throws {
        card = try RestaurantCardResponse(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        address = try container.decodeIfPresent(String.self, forKey: .address)
        phone = try container.decodeIfPresent(String.self, forKey: .phone)
        booking = try container.decodeIfPresent(Booking.self, forKey: .booking)
        priceRange = try container.decodeIfPresent(String.self, forKey: .priceRange)
        hours = try container.decodeList([Hours].self, forKey: .hours)
        dishes = try container.decodeList([DishResponse].self, forKey: .dishes)
        menuUrl = try container.decodeIfPresent(URL.self, forKey: .menuUrl)
        menuPhotoUrls = try container.decodeList([URL].self, forKey: .menuPhotoUrls)
    }

    struct Booking: Decodable, Sendable {
        let provider: String
        let url: URL
    }

    struct Hours: Decodable, Sendable {
        let weekday: Int
        let opens: LocalTime
        let closes: LocalTime
    }

    struct DishResponse: Decodable, Sendable {
        let name: String
        let photoUrl: URL?
    }

    private enum CodingKeys: String, CodingKey {
        case address
        case phone
        case booking
        case priceRange
        case hours
        case dishes
        case menuUrl
        case menuPhotoUrls
    }
}
