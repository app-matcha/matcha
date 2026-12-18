//
//  MeResponse.swift
//  Matcha
//

nonisolated struct MeResponse: Decodable, Sendable {
    struct Stats: Decodable, Sendable {
        let liked: Int?
        let saved: Int?
        let reviews: Int?
    }

    struct Share: Decodable, Sendable {
        let category: String
        let percent: Int
    }

    let name: String?
    let username: String?
    let memberSince: String?
    let stats: Stats?
    // swiftlint:disable:next discouraged_optional_collection - the API leaves the field out
    let tasteShares: [Share]?

    var profile: UserProfile {
        UserProfile(
            name: name ?? "",
            username: username ?? "",
            memberSinceYear: memberSince.flatMap { Int($0.prefix(4)) } ?? 0,
            liked: stats?.liked ?? 0,
            saved: stats?.saved ?? 0,
            reviews: stats?.reviews ?? 0,
            tasteShares: (tasteShares ?? []).map { TasteShare(label: $0.category, percent: $0.percent) }
        )
    }
}
