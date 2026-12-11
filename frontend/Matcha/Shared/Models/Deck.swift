//
//  Deck.swift
//  Matcha
//

import Foundation

nonisolated struct Deck: Sendable {
    var id: UUID?
    let restaurants: [Restaurant]
    let isOffline: Bool
}
