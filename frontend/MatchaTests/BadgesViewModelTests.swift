//
//  BadgesViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct BadgesViewModelTests {
    private func makeViewModel(defaults: UserDefaults? = nil) async throws -> BadgesViewModel {
        let defaults = try defaults ?? #require(UserDefaults(suiteName: "BadgesViewModelTests-\(UUID().uuidString)"))
        let viewModel = BadgesViewModel(service: SampleListsService(), defaults: defaults)
        await viewModel.load()
        return viewModel
    }

    @Test func splitsEarnedFromInProgress() async throws {
        let viewModel = try await makeViewModel()
        #expect(viewModel.earned.map(\.list.id) == ["top-5-asian-in-lisbon", "sushi-worth-booking"])
        #expect(viewModel.earned.count + viewModel.inProgress.count == SampleData.lists.count)
        let noneComplete = viewModel.inProgress.allSatisfy { !$0.isComplete }
        #expect(noneComplete)
    }

    @Test func inProgressIsClosestToDoneFirst() async throws {
        let viewModel = try await makeViewModel()
        let counts = viewModel.inProgress.map(\.visitedCount)
        #expect(counts == counts.sorted(by: >))
    }

    @Test func profileShowsEarnedFirst() async throws {
        let viewModel = try await makeViewModel()
        #expect(viewModel.highlights.count == 3)
        let topTwoComplete = viewModel.highlights.prefix(2).allSatisfy(\.isComplete)
        #expect(topTwoComplete)
    }

    @Test func failedLoadSaysSoUntilItLoads() async throws {
        let service = FailingListsService()
        service.error = URLError(.notConnectedToInternet)
        let defaults = try #require(UserDefaults(suiteName: "BadgesViewModelTests-\(UUID().uuidString)"))
        let viewModel = BadgesViewModel(service: service, defaults: defaults)

        await viewModel.load()
        #expect(viewModel.phase == .failed)

        service.error = nil
        await viewModel.load()
        #expect(viewModel.phase == .loaded)
    }

    @Test func badgeIsNewForAWeek() async throws {
        let viewModel = try await makeViewModel()
        let progress = try #require(viewModel.earned.first)
        let earnedAt = try #require(progress.earnedAt)

        #expect(viewModel.isNew(progress, now: earnedAt.addingTimeInterval(60)))
        #expect(!viewModel.isNew(progress, now: earnedAt.addingTimeInterval(8 * 24 * 60 * 60)))
    }

    @Test func celebratesANewBadgeOnlyOnItsFirstOpening() async throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = try await makeViewModel(defaults: defaults)
        let progress = try #require(viewModel.earned.first)
        let earnedAt = try #require(progress.earnedAt)
        let now = earnedAt.addingTimeInterval(60)

        #expect(viewModel.opensCelebration(progress, now: now))
        #expect(!viewModel.opensCelebration(progress, now: now))

        let relaunched = try await makeViewModel(defaults: defaults)
        #expect(!relaunched.opensCelebration(progress, now: now))
    }

    @Test func neverCelebratesAnOldBadge() async throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = try await makeViewModel(defaults: defaults)
        let progress = try #require(viewModel.earned.first)
        let earnedAt = try #require(progress.earnedAt)

        #expect(!viewModel.opensCelebration(progress, now: earnedAt.addingTimeInterval(8 * 24 * 60 * 60)))
    }
}
