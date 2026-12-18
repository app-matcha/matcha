//
//  ExploreShelvesResponse.swift
//  Matcha
//

import Foundation

nonisolated struct ExploreShelvesResponse: Decodable, Sendable {
    let hot: [RestaurantResponse]
    let new: [RestaurantResponse]
}
