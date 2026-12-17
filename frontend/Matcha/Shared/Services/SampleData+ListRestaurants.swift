//
//  SampleData+ListRestaurants.swift
//  Matcha
//

import Foundation

extension SampleData {
    /// The places on the sample lists, so their restaurant pages open without the backend.
    static let listRestaurants: [Restaurant] = {
        var seen = Set<Restaurant.ID>()
        return lists.flatMap(\.places).filter { seen.insert($0.restaurantID).inserted }.map(restaurant(for:))
    }()

    private nonisolated static func restaurant(for place: ListPlace) -> Restaurant {
        Restaurant(
            id: place.restaurantID,
            name: place.name,
            category: nil,
            cuisine: LocalizedStringResource(stringLiteral: place.cuisine),
            priceLevel: place.priceLevel ?? 0,
            neighbourhood: "",
            rating: nil,
            reviewCount: nil,
            distance: nil,
            closesAt: nil,
            tasteFit: nil,
            isTopRated: false,
            highlight: nil,
            summary: nil,
            matchReasons: [],
            dishes: [],
            photos: place.photos,
            address: "",
            phone: ""
        )
    }
}
