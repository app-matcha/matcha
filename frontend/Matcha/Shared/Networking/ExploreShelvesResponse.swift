//
//  ExploreShelvesResponse.swift
//  Matcha
//

import Foundation

nonisolated struct ExploreShelvesResponse: Decodable, Sendable {
    let hot: [RestaurantCardResponse]
    let new: [RestaurantCardResponse]
}
