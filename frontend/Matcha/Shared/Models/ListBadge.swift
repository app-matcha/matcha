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
        face: Color(.badgeAsianFace),
        lip: Color(.badgeAsianLip)
    )

    static let sushi = ListBadge(
        art: .coinSushi,
        face: Color(.badgeSushiFace),
        lip: Color(.badgeSushiLip)
    )

    static let italian = ListBadge(
        art: .coinItalian,
        face: Color(.badgeItalianFace),
        lip: Color(.badgeItalianLip)
    )

    static let oldSchool = ListBadge(
        art: .coinOldSchool,
        face: Color(.badgeOldSchoolFace),
        lip: Color(.badgeOldSchoolLip)
    )

    static let petiscos = ListBadge(
        art: .coinPetiscos,
        face: Color(.badgePetiscosFace),
        lip: Color(.badgePetiscosLip)
    )

    static let tasting = ListBadge(
        art: .coinTasting,
        face: Color(.badgeTastingFace),
        lip: Color(.badgeTastingLip)
    )

    static let cais = ListBadge(
        art: .coinCais,
        face: Color(.badgeCaisFace),
        lip: Color(.badgeCaisLip)
    )

    static let principe = ListBadge(
        art: .coinPrincipe,
        face: Color(.badgePrincipeFace),
        lip: Color(.badgePrincipeLip)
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
