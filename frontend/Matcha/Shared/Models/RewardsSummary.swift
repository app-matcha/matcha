//
//  RewardsSummary.swift
//  Matcha
//

import Foundation

nonisolated struct RewardsSummary: Sendable {
    let month: Date
    let newPlaces: Int
    let newPlacesGoal: Int
    let goalBonus: Int
    let stamps: [PassportStamp]
    let stampTotal: Int
    let tasks: [RewardTask]
}
