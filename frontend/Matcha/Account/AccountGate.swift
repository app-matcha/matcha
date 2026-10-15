//
//  AccountGate.swift
//  Matcha
//

import Foundation

/// Why the app is asking for an account. Keeping saves can be skipped; the rest block the action.
enum AccountGate: Identifiable, Hashable {
    case keepSaves(restaurantName: String)
    case book(restaurantName: String, time: Date?)
    case checkIn
    case review

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .keepSaves:
            LocalizedStringResource("Keep your saves", comment: "Account prompt: title after a guest's first save")
        case .book:
            LocalizedStringResource("Add your email to book", comment: "Account prompt: title when a guest books")
        case .checkIn:
            LocalizedStringResource(
                "Add your email to check in",
                comment: "Account prompt: title when a guest checks in"
            )
        case .review:
            LocalizedStringResource(
                "Add your email to post a review",
                comment: "Account prompt: title when a guest writes a review"
            )
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .keepSaves(let name):
            LocalizedStringResource(
                "\(name) is saved on this phone. Add your email so it’s not lost if you switch phones.",
                comment: "Account prompt after the first save; the value is the restaurant name"
            )
        case .book(let name, _):
            LocalizedStringResource(
                "\(name) sends your confirmation and any changes by email. Your swipes and saves come with you.",
                comment: "Account prompt before booking; the value is the restaurant name"
            )
        case .checkIn:
            LocalizedStringResource(
                "Check-ins earn leaves, so they need an account. Your swipes and saves come with you.",
                comment: "Account prompt before checking in"
            )
        case .review:
            LocalizedStringResource(
                "Reviews are public, so they need a name behind them. Your swipes and saves come with you.",
                comment: "Account prompt before writing a review"
            )
        }
    }

    var dismissTitle: LocalizedStringResource {
        if case .keepSaves = self {
            LocalizedStringResource("Not now", comment: "Account prompt: skips adding an email after a save")
        } else {
            LocalizedStringResource("Cancel", comment: "Account prompt: backs out of an action that needs an account")
        }
    }
}
