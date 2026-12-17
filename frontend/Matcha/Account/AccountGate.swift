//
//  AccountGate.swift
//  Matcha
//

import Foundation

/// Why the app is asking for an account.
enum AccountGate: Identifiable, Hashable {
    case keepSaves(restaurantName: String)

    var id: Self { self }

    var title: LocalizedStringResource {
        LocalizedStringResource("Keep your saves", comment: "Account prompt: title after a guest's first save")
    }

    var message: LocalizedStringResource {
        switch self {
        case .keepSaves(let name):
            LocalizedStringResource(
                "\(name) is saved on this phone. Add your email so it’s not lost if you switch phones.",
                comment: "Account prompt after the first save; the value is the restaurant name"
            )
        }
    }

    var dismissTitle: LocalizedStringResource {
        LocalizedStringResource("Not now", comment: "Account prompt: skips adding an email after a save")
    }
}
