//
//  RewardsService.swift
//  Matcha
//

final class RewardsService {
    func balance() -> LeavesBalance {
        SampleData.balance
    }

    func summary() -> RewardsSummary {
        SampleData.rewardsSummary
    }
}
