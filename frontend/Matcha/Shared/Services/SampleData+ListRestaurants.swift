//
//  SampleData+ListRestaurants.swift
//  Matcha
//

import Foundation

extension SampleData {
    /// The places on the sample lists, so their restaurant pages open without the backend.
    /// ListRestaurants.json holds them in the backend's restaurant detail shape, generated from the dataset repo's
    /// maps.csv and photos.csv. Places missing from the dataset carry only their name, cuisine and address.
    static let listRestaurants: [Restaurant] = loadListRestaurants()

    nonisolated private static func loadListRestaurants() -> [Restaurant] {
        guard let url = Bundle.main.url(forResource: "ListRestaurants", withExtension: "json"),
            let data = try? Data(contentsOf: url)
        else { return [] }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return ((try? decoder.decode([RestaurantResponse].self, from: data)) ?? []).map(\.restaurant)
    }
}
