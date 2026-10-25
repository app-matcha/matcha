//
//  ReviewDraft.swift
//  Matcha
//

nonisolated struct ReviewDraft: Sendable {
    let restaurantID: Restaurant.ID
    /// 1...5 stars.
    let rating: Int
    let tags: Set<ReviewTag>
    let text: String
    let hasPhoto: Bool
}
