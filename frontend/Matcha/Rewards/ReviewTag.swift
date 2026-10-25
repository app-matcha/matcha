//
//  ReviewTag.swift
//  Matcha
//

import Foundation

nonisolated enum ReviewTag: CaseIterable, Sendable {
    case greatFood
    case friendly
    case goodValue
    case cosy
    case quick
    case dateWorthy

    var title: LocalizedStringResource {
        switch self {
        case .greatFood: LocalizedStringResource("Great food", comment: "Write a review: tag chip")
        case .friendly: LocalizedStringResource("Friendly", comment: "Write a review: tag chip")
        case .goodValue: LocalizedStringResource("Good value", comment: "Write a review: tag chip")
        case .cosy: LocalizedStringResource("Cosy", comment: "Write a review: tag chip")
        case .quick: LocalizedStringResource("Quick", comment: "Write a review: tag chip, for fast service")
        case .dateWorthy: LocalizedStringResource("Date-worthy", comment: "Write a review: tag chip")
        }
    }
}
