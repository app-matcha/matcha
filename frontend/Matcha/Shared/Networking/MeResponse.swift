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

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        username = try container.decodeIfPresent(String.self, forKey: .username)
        memberSince = try container.decodeIfPresent(Date.self, forKey: .memberSince)
        stats = try container.decodeIfPresent(Stats.self, forKey: .stats)
        tasteShares = try container.decodeList([Share].self, forKey: .tasteShares)
    }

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

    private enum CodingKeys: String, CodingKey {
        case name
        case username
        case memberSince
        case stats
        case tasteShares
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
