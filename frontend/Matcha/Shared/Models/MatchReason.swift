//
//  MatchReason.swift
//  Matcha
//

import Foundation

nonisolated struct MatchReason: Identifiable, Sendable {
    enum Kind: Sendable {
        case liked
        case price
        case distance
        case dietary
        case openUntil
    }

    let id: Int
    let kind: Kind
    let text: LocalizedStringResource
}
