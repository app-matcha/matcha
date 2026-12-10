//
//  Area.swift
//  Matcha
//

import Foundation

nonisolated struct Area: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let distance: Measurement<UnitLength>?
    var placeCount = 0
}
