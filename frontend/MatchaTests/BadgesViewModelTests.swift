//
//  BadgesViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing
@testable import Matcha

@MainActor
struct BadgesViewModelTests {
    private let viewModel = BadgesViewModel(service: ListsService(usesBackend: false))

    @Test func splitsEarnedFromInProgress() {
        #expect(viewModel.earned.map(\.list.id) == ["top-5-asian-in-lisbon", "sushi-worth-booking"])
        #expect(viewModel.earned.count + viewModel.inProgress.count == SampleData.lists.count)
        #expect(viewModel.inProgress.allSatisfy { !$0.isComplete })
    }

    @Test func inProgressIsClosestToDoneFirst() {
        let counts = viewModel.inProgress.map(\.visitedCount)
        #expect(counts == counts.sorted(by: >))
    }

    @Test func profileShowsEarnedFirst() {
        #expect(viewModel.highlights.count == 3)
        #expect(viewModel.highlights.prefix(2).allSatisfy { $0.isComplete })
    }

    @Test func badgeIsNewForAWeek() throws {
        let progress = try #require(viewModel.earned.first)
        let earnedAt = try #require(progress.earnedAt)

        #expect(viewModel.isNew(progress, now: earnedAt.addingTimeInterval(60)))
        #expect(viewModel.isNew(progress, now: earnedAt.addingTimeInterval(8 * 24 * 60 * 60)) == false)
    }

    @Test func noBadgesWithTheBackend() {
        #expect(BadgesViewModel(service: ListsService(usesBackend: true)).highlights.isEmpty)
    }
}
