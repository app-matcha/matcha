//
//  MatchReason.swift
//  Matcha
//

import Foundation

nonisolated struct MatchReason: Identifiable, Sendable {
    let id: Int
    let kind: Kind
    let text: LocalizedStringResource

    enum Kind: Sendable {
        case liked
        case price
        case distance
        case dietary
        case openUntil
    }
}
