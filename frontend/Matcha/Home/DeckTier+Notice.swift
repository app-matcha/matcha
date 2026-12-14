//
//  DeckTier+Notice.swift
//  Matcha
//

import Foundation

extension DeckTier {
    /// What Home says once when the deck first reaches this tier.
    var notice: LocalizedStringResource {
        switch self {
        case .nearby, .further:
            LocalizedStringResource(
                "Showing spots a bit further out",
                comment: "Home: toast when the deck runs out of places nearby and carries on with ones further away"
            )
        case .secondLook:
            LocalizedStringResource(
                "A second look at spots you skipped",
                comment: "Home: toast when the deck runs out of new places and shows skipped ones again"
            )
        }
    }
}
