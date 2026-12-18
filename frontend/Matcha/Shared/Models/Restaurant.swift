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

    /// `priceLevel` as VoiceOver reads it in place of the € signs, e.g. "Price: moderate".
    var spokenPriceLevel: String? {
        let level: String
        switch priceLevel {
        case 1: level = String(localized: "inexpensive", comment: "VoiceOver: price level 1, one € sign")
        case 2: level = String(localized: "moderate", comment: "VoiceOver: price level 2, two € signs")
        case 3: level = String(localized: "expensive", comment: "VoiceOver: price level 3, three € signs")
        case 4: level = String(localized: "very expensive", comment: "VoiceOver: price level 4, four € signs")
        default: return nil
        }
        return String(localized: "Price: \(level)", comment: "VoiceOver: a place's price level, e.g. Price: moderate")
    }

    var appleMapsURL: URL? {
        url(
            base: "https://maps.apple.com/",
            [
                URLQueryItem(name: "q", value: name),
                address.isEmpty ? nil : URLQueryItem(name: "address", value: address),
            ]
            .compactMap(\.self))
    }

    var directionsURL: URL? {
        url(base: "https://maps.apple.com/", [URLQueryItem(name: "daddr", value: placeQuery)])
    }

    var googleMapsURL: URL? {
        url(
            base: "https://www.google.com/maps/search/",
            [
                URLQueryItem(name: "api", value: "1"),
                URLQueryItem(name: "query", value: placeQuery),
            ])
    }

    private var placeQuery: String {
        address.isEmpty ? name : "\(name), \(address)"
    }

    private func url(base: String, _ queryItems: [URLQueryItem]) -> URL? {
        var components = URLComponents(string: base)
        components?.queryItems = queryItems
        return components?.url
    }

    nonisolated struct Booking: Sendable {
        let provider: String
        let url: URL
    }

    enum BookingOption {
        case online(provider: String, url: URL)
        case call(URL)
        case walkIn
    }
}
