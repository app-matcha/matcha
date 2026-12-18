//
//  ListProgress+Engraving.swift
//  Matcha
//

import Foundation

extension ListProgress {
    /// The text engraved around the back of the badge coin: the list's title and the month the badge was earned.
    var engraving: String {
        let month = (earnedAt ?? .now).formatted(.dateTime.month(.abbreviated).year())
        return String(
            localized: "Matcha · \(list.title) · \(month) ·",
            comment: "Badge back: text engraved around the coin; the values are the list's title and the month earned"
        )
        .uppercased()
    }
}
