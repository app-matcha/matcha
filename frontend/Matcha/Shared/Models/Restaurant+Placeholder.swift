//
//  Restaurant+Placeholder.swift
//  Matcha
//

import Foundation

extension Restaurant {
    /// A stand-in for a card while places load, drawn redacted, so only the length of its text shows.
    static func placeholder(id: Restaurant.ID) -> Restaurant {
        Restaurant(
            id: id,
            name: "Restaurant name",
            category: nil,
            cuisine: LocalizedStringResource(stringLiteral: "Cuisine · Cuisine"),
            priceLevel: 2,
            neighbourhood: "Neighbourhood",
            rating: nil,
            reviewCount: nil,
            distance: nil,
            closesAt: nil,
            tasteFit: nil,
            highlight: nil,
            summary: nil,
            matchReasons: [],
            dishes: [],
            photos: [],
            address: "",
            phone: ""
        )
    }
}
