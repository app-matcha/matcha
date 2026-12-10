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

    struct TasteShare: Decodable, Sendable {
        let category: String
        let percent: Int
    }

    let name: String?
    let username: String?
    let homeAreaId: String?
    let memberSince: String?
    let stats: Stats?
    let tasteShares: [TasteShare]?

    var profile: UserProfile {
        UserProfile(
            name: name ?? "",
            username: username ?? "",
            homeAreaID: homeAreaId ?? "",
            memberSinceYear: memberSince.flatMap { Int($0.prefix(4)) } ?? 0,
            liked: stats?.liked ?? 0,
            saved: stats?.saved ?? 0,
            reviews: stats?.reviews ?? 0,
            tasteShares: (tasteShares ?? []).compactMap { share in
                FoodCategory(rawValue: share.category).map { ($0, share.percent) }
            }
        )
    }
}
