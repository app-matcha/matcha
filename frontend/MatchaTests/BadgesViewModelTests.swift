//
//  BadgesViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct BadgesViewModelTests {
    private func makeViewModel(defaults: UserDefaults = .standard) async -> BadgesViewModel {
        let viewModel = BadgesViewModel(service: ListsService(usesBackend: false), defaults: defaults)
        await viewModel.load()
        return viewModel
    }

    @Test func splitsEarnedFromInProgress() async {
        let viewModel = await makeViewModel()
        #expect(viewModel.earned.map(\.list.id) == ["top-5-asian-in-lisbon", "sushi-worth-booking"])
        #expect(viewModel.earned.count + viewModel.inProgress.count == SampleData.lists.count)
        #expect(viewModel.inProgress.allSatisfy { !$0.isComplete })
    }

    @Test func inProgressIsClosestToDoneFirst() async {
        let viewModel = await makeViewModel()
        let counts = viewModel.inProgress.map(\.visitedCount)
        #expect(counts == counts.sorted(by: >))
    }

    @Test func profileShowsEarnedFirst() async {
        let viewModel = await makeViewModel()
        #expect(viewModel.highlights.count == 3)
        let topTwoComplete = viewModel.highlights.prefix(2).allSatisfy(\.isComplete)
        #expect(topTwoComplete)
    }

    @Test func badgeIsNewForAWeek() async throws {
        let viewModel = await makeViewModel()
        let progress = try #require(viewModel.earned.first)
        let earnedAt = try #require(progress.earnedAt)

        #expect(viewModel.isNew(progress, now: earnedAt.addingTimeInterval(60)))
        #expect(viewModel.isNew(progress, now: earnedAt.addingTimeInterval(8 * 24 * 60 * 60)) == false)
    }

    @Test func celebratesANewBadgeOnlyOnItsFirstOpening() async throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = await makeViewModel(defaults: defaults)
        let progress = try #require(viewModel.earned.first)
        let earnedAt = try #require(progress.earnedAt)
        let now = earnedAt.addingTimeInterval(60)

        #expect(viewModel.opensCelebration(progress, now: now))
        #expect(viewModel.opensCelebration(progress, now: now) == false)

        let relaunched = await makeViewModel(defaults: defaults)
        #expect(relaunched.opensCelebration(progress, now: now) == false)
    }

    @Test func neverCelebratesAnOldBadge() async throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = await makeViewModel(defaults: defaults)
        let progress = try #require(viewModel.earned.first)
        let earnedAt = try #require(progress.earnedAt)

        #expect(viewModel.opensCelebration(progress, now: earnedAt.addingTimeInterval(8 * 24 * 60 * 60)) == false)
    }
}
