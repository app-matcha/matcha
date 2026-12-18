//
//  ListBadge.swift
//  Matcha
//

import DeveloperToolsSupport
import SwiftUI

/// The coin a list awards: its illustration on a face in the list's colour.
nonisolated struct ListBadge: Sendable {
    let art: ImageResource
    let face: Color
    /// The darker edge of the face.
    let lip: Color
}

extension ListBadge {
    static let asian = ListBadge(
        art: .coinAsian,
        face: Color(red: 1, green: 0.294, blue: 0.294),
        lip: Color(red: 0.839, green: 0.192, blue: 0.192)
    )

    static let sushi = ListBadge(
        art: .coinSushi,
        face: Color(red: 0.11, green: 0.69, blue: 0.965),
        lip: Color(red: 0.071, green: 0.529, blue: 0.769)
    )

    static let italian = ListBadge(
        art: .coinItalian,
        face: Color(red: 0.345, green: 0.8, blue: 0.008),
        lip: Color(red: 0.275, green: 0.639, blue: 0.008)
    )

    static let oldSchool = ListBadge(
        art: .coinOldSchool,
        face: Color(red: 0.169, green: 0.439, blue: 0.788),
        lip: Color(red: 0.122, green: 0.337, blue: 0.627)
    )

    static let petiscos = ListBadge(
        art: .coinPetiscos,
        face: Color(red: 1, green: 0.588, blue: 0),
        lip: Color(red: 0.851, green: 0.498, blue: 0)
    )

    static let tasting = ListBadge(
        art: .coinTasting,
        face: Color(red: 0.478, green: 0.294, blue: 0.769),
        lip: Color(red: 0.361, green: 0.212, blue: 0.6)
    )

    static let cais = ListBadge(
        art: .coinCais,
        face: Color(red: 0.91, green: 0.251, blue: 0.431),
        lip: Color(red: 0.745, green: 0.204, blue: 0.353)
    )

    static let principe = ListBadge(
        art: .coinPrincipe,
        face: Color(red: 1, green: 0.784, blue: 0),
        lip: Color(red: 0.878, green: 0.659, blue: 0)
    )

    /// The badge for a slug from the server, matched on the word it is named after.
    static func named(_ slug: String?) -> ListBadge {
        let badges: [(String, ListBadge)] = [
            ("asian", asian), ("sushi", sushi), ("italian", italian), ("old-school", oldSchool),
            ("petiscos", petiscos), ("tasting", tasting), ("cais", cais), ("principe", principe),
        ]
        return badges.first { slug?.contains($0.0) == true }?.1 ?? cais
    }
}
