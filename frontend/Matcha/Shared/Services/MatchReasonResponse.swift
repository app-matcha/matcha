//
//  MatchReasonResponse.swift
//  Matcha
//

import Foundation

nonisolated struct MatchReasonResponse: Decodable, Sendable {
    struct Values: Decodable, Sendable {
        let count: Int?
        let tag: String?
        let level: Int?
        let meters: Int?
        let time: String?
    }

    let kind: String
    let values: Values?

    func reason(id: Int) -> MatchReason? {
        guard let (kind, text) = content else { return nil }
        return MatchReason(id: id, kind: kind, text: text)
    }

    private var content: (MatchReason.Kind, LocalizedStringResource)? {
        switch kind {
        case "liked":
            guard let count = values?.count, let tag = values?.tag else { return nil }
            let food = tag.replacing("-", with: " ")
            return (
                .liked,
                LocalizedStringResource(
                    "You liked \(count) \(food) spots",
                    comment: "Why this match: reason, a count of liked places and a cuisine"
                )
            )
        case "price":
            return (
                .price,
                LocalizedStringResource(
                    "Same price range as your saves",
                    comment: "Why this match: reason about price"
                )
            )
        case "distance":
            guard let meters = values?.meters else { return nil }
            return (
                .distance,
                LocalizedStringResource(
                    "\(meters) m from you",
                    comment: "Why this match: reason, distance in metres"
                )
            )
        case "open_until":
            guard let time = values?.time else { return nil }
            return (
                .openUntil,
                LocalizedStringResource(
                    "Open till \(time)",
                    comment: "Match screen: closing time reason"
                )
            )
        case "dietary":
            return (
                .dietary,
                LocalizedStringResource(
                    "Fits your dietary needs",
                    comment: "Why this match: reason about dietary needs"
                )
            )
        default:
            return nil
        }
    }
}
