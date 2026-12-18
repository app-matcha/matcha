//
//  MatchRule.swift
//  Matcha
//

/// Decides when a like shows the match screen: the place fits at least 90 %, an earlier like happened this session,
/// and no match has been shown yet this session.
struct MatchRule {
    private var likeCount = 0
    private var hasShownMatch = false

    /// Counts the like and returns true when it shows the match.
    mutating func like(_ restaurant: Restaurant) -> Bool {
        defer { likeCount += 1 }
        guard let tasteFit = restaurant.tasteFit, tasteFit >= 90, likeCount > 0, !hasShownMatch else { return false }
        hasShownMatch = true
        return true
    }

    /// A rewound like no longer counts.
    mutating func unlike() {
        likeCount -= 1
    }
}
