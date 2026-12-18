//
//  MeResponse.swift
//  Matcha
//

import Foundation

nonisolated struct MeResponse: Decodable, Sendable {
    let name: String?
    let username: String?
    let memberSince: Date?
    let stats: Stats?
    let tasteShares: [Share]

    var profile: UserProfile {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return UserProfile(
            name: name ?? "",
            username: username ?? "",
            memberSinceYear: memberSince.map { calendar.component(.year, from: $0) } ?? 0,
            liked: stats?.liked ?? 0,
            saved: stats?.saved ?? 0,
            reviews: stats?.reviews ?? 0,
            tasteShares: tasteShares.map { TasteShare(label: $0.category, percent: $0.percent) }
        )
    }

    struct Stats: Decodable, Sendable {
        let liked: Int?
        let saved: Int?
        let reviews: Int?
    }

    struct Share: Decodable, Sendable {
        let category: String
        let percent: Int
    }
}
