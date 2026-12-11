//
//  AreaResponse.swift
//  Matcha
//

import Foundation

nonisolated struct AreaResponse: Decodable, Sendable {
    let id: String
    let name: String
    let placeCount: Int?
    let distanceM: Int?

    var area: Area {
        Area(
            id: id,
            name: name,
            distance: distanceM.map { Measurement(value: Double($0), unit: UnitLength.meters) },
            placeCount: placeCount ?? 0
        )
    }
}
