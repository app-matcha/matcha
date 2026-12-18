//
//  MatchReasonResponse.swift
//  Matcha
//

import Foundation

nonisolated struct MatchReasonResponse: Decodable, Sendable {
    let kind: Kind
    let values: Values?

    private var content: (MatchReason.Kind, LocalizedStringResource)? {
        switch kind {
        case .liked:
            guard let count = values?.count, let tag = values?.tag else { return nil }
            let food = tag.replacing("-", with: " ")
            return (
                .liked,
                LocalizedStringResource(
                    "You liked \(count) \(food) spots",
                    comment: "Why this match: reason, a count of liked places and a cuisine"
                )
            )
        case .price:
            return (
                .price,
                LocalizedStringResource(
                    "Same price range as your saves",
                    comment: "Why this match: reason about price"
                )
            )
        case .distance:
            guard let meters = values?.meters else { return nil }
            return (
                .distance,
                LocalizedStringResource(
                    "\(meters) m from you",
                    comment: "Why this match: reason, distance in metres"
                )
            )
        case .openUntil:
            guard let time = values?.time else { return nil }
            return (
                .openUntil,
                LocalizedStringResource(
                    "Open till \(time)",
                    comment: "Match screen: closing time reason"
                )
            )
        case .dietary:
            return (
                .dietary,
                LocalizedStringResource(
                    "Fits your dietary needs",
                    comment: "Why this match: reason about dietary needs"
                )
            )
        case .friends:
            return nil
        }
    }

    /// The reason as the app words it, or nil for a kind the app has no sentence for yet (friends) or one whose
    /// values are missing.
    func reason(id: Int) -> MatchReason? {
        guard let (kind, text) = content else { return nil }
        return MatchReason(id: id, kind: kind, text: text)
    }

    nonisolated enum Kind: String, Decodable, Sendable {
        case liked
        case price
        case distance
        case dietary
        case openUntil = "open_until"
        case friends
    }

    struct Values: Decodable, Sendable {
        let count: Int?
        let tag: String?
        let level: Int?
        let meters: Int?
        let time: String?
    }
}
