//
//  DiscoverFilters.swift
//  Matcha
//

import Foundation

struct DiscoverFilters: Equatable {
    var distanceKm: Double = 1
    /// Price levels 1...3, shown as that many € signs.
    var prices: Set<Int> = [1, 2, 3]
    var openNow = false
    var lateNight = false
    var vegetarian = false
    var vegan = false
    var glutenFree = false
}

extension DiscoverFilters {
    func queryItems(nearby: Bool) -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        if nearby { items.append(URLQueryItem(name: "distance_km", value: String(distanceKm))) }
        if !prices.isEmpty, prices != [1, 2, 3] {
            items += prices.sorted().map { URLQueryItem(name: "prices", value: String($0)) }
        }
        if openNow { items.append(URLQueryItem(name: "open_now", value: "true")) }
        if lateNight { items.append(URLQueryItem(name: "late_night", value: "true")) }
        let diets = [(vegetarian, "vegetarian"), (vegan, "vegan"), (glutenFree, "gluten_free")]
        items += diets.filter(\.0).map { URLQueryItem(name: "dietary", value: $0.1) }
        return items
    }
}
