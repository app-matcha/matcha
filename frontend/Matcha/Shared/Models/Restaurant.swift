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
    var bookingURL: URL?
    var photoURLs: [URL] = []

    /// Each cuisine in `cuisine`, most specific first, e.g. ["Ramen", "Japanese"].
    var cuisineTags: [String] {
        String(localized: cuisine).split(separator: " · ").map(String.init)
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
