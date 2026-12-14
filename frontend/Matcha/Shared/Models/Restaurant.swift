//
//  Restaurant.swift
//  Matcha
//

import DeveloperToolsSupport
import Foundation

nonisolated struct Restaurant: Identifiable, Sendable {
    let id: String
    let name: String
    let category: FoodCategory?
    let cuisine: LocalizedStringResource
    /// 1...3, shown as that many € signs.
    let priceLevel: Int
    let neighbourhood: String
    let rating: Double?
    let reviewCount: Int?
    let distance: Measurement<UnitLength>?
    /// Absent when the place is closed now.
    let closesAt: DateComponents?
    /// Percent, 0...100.
    let tasteFit: Int?
    let isTopRated: Bool
    let highlight: LocalizedStringResource?
    let summary: LocalizedStringResource?
    let matchReasons: [MatchReason]
    let dishes: [Dish]
    let photos: [ImageResource]
    let address: String
    let phone: String
    var booking: Booking?
    var photoURLs: [URL] = []
    /// Per person, e.g. "€15–20" or "€50+".
    var priceRange: String?
    var hours: [OpeningInterval] = []
    var menuURL: URL?
    var menuPhotoURLs: [URL] = []
    var deckTier = DeckTier.nearby

    nonisolated struct Booking: Sendable {
        let provider: String
        let url: URL
    }

    enum BookingOption {
        case online(provider: String, url: URL)
        case call(URL)
        case walkIn
    }

    var bookingOption: BookingOption {
        if let booking {
            return .online(provider: booking.provider, url: booking.url)
        }
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        if !digits.isEmpty, let url = URL(string: "tel:\(digits)") {
            return .call(url)
        }
        return .walkIn
    }

    /// Each cuisine in `cuisine`, most specific first, e.g. ["Ramen", "Japanese"].
    var cuisineTags: [String] {
        String(localized: cuisine).split(separator: " · ").map(String.init)
    }

    /// `distance` as a card shows it: metres to the nearest 10 below 1 km, then kilometres to one decimal.
    var cardDistance: Measurement<UnitLength>? {
        guard let meters = distance?.converted(to: .meters).value else { return nil }
        return meters < 995
            ? Measurement(value: (meters / 10).rounded() * 10, unit: .meters)
            : Measurement(value: (meters / 100).rounded() / 10, unit: .kilometers)
    }

    var photoCount: Int {
        max(photos.count, photoURLs.count)
    }

    var mapsURL: URL? {
        var components = URLComponents(string: "https://www.google.com/maps/search/")
        components?.queryItems = [
            URLQueryItem(name: "api", value: "1"),
            URLQueryItem(name: "query", value: "\(name), \(address)")
        ]
        return components?.url
    }
}
