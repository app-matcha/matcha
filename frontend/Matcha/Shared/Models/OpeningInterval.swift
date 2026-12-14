//
//  OpeningInterval.swift
//  Matcha
//

import Foundation

nonisolated struct OpeningInterval: Hashable, Sendable {
    /// ISO 8601, 1 is Monday.
    let weekday: Int
    /// Minutes after midnight.
    let opens: Int
    /// Minutes after midnight, 1440 for midnight; earlier than `opens` when it closes after midnight.
    let closes: Int
}
