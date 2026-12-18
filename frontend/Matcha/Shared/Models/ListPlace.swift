//
//  ListPlace.swift
//  Matcha
//

import CoreLocation
import Foundation

nonisolated struct ListPlace: Identifiable, Sendable {
    let restaurantID: Restaurant.ID
    let name: String

    /// Most specific first, e.g. "Noodles · Chinese".
    let cuisine: String

    /// 1...4, shown as that many € signs.
    let priceLevel: Int?
    let latitude: Double?
    let longitude: Double?
    let tag: String?
    let layout: Layout
    let blurb: String
    let order: String?

    /// Empty for places the dataset doesn't have yet.
    let photos: [URL]

    var id: Restaurant.ID { restaurantID }

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// e.g. "Noodles · Chinese · €€".
    var metaLine: String {
        guard let priceLevel, priceLevel > 0 else { return cuisine }
        return "\(cuisine) · \(String(repeating: "€", count: priceLevel))"
    }

    /// `metaLine` for VoiceOver, which would read the € signs as "euro euro".
    var spokenMetaLine: String {
        guard let priceLevel, priceLevel > 0 else { return cuisine }
        let price = String(
            localized: "Price level \(priceLevel) of 4",
            comment: "VoiceOver: a place's price level, read instead of its € signs"
        )
        return "\(cuisine) · \(price)"
    }

    nonisolated enum Layout: String, Decodable, Sendable {
        /// A full-width photo with the rank or tag on it.
        case lead
        /// One rounded photo under the name.
        case inset
        /// Two rounded photos side by side under the name.
        case pair
    }
}
