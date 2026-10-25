//
//  DiscoverFilters.swift
//  Matcha
//

/// Defaults mirror the Filters sheet frame.
struct DiscoverFilters: Equatable {
    var distanceKm: Double = 1
    /// Price levels 1...3, shown as that many € signs.
    var prices: Set<Int> = [1, 2]
    var openNow = true
    var lateNight = false
    var vegetarian = true
    var vegan = false
    var glutenFree = false
}
