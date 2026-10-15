//
//  RewardTask.swift
//  Matcha
//

import Foundation

nonisolated struct RewardTask: Identifiable, Hashable, Sendable {
    enum Kind: Sendable {
        case review
        case bookWithFriends
        case checkIn
    }

    let id: Kind
    let title: LocalizedStringResource
    let status: LocalizedStringResource
    /// 0...1.
    let progress: Double
    let leaves: Int
    let isDone: Bool

    // NOTE: equality and hashing use id only, since LocalizedStringResource isn't guaranteed Hashable.
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
