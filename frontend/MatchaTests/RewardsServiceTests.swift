//
//  RewardsServiceTests.swift
//  MatchaTests
//

import Testing
@testable import Matcha

@MainActor
struct RewardsServiceTests {
    @Test func balanceIs1250LeavesAnd4Cups() {
        let balance = RewardsService().balance()
        #expect(balance.leaves == 1250)
        #expect(balance.cupsThisMonth == 4)
    }

    @Test func summaryHasFourStampsThreeEarned() {
        let stamps = RewardsService().summary().stamps
        #expect(stamps.count == 4)
        #expect(stamps.filter(\.isEarned).count == 3)
    }
}
