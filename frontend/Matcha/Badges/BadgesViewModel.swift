//
//  BadgesViewModel.swift
//  Matcha
//

import Foundation

@MainActor @Observable final class BadgesViewModel {
    /// How long an earned badge keeps its NEW tag.
    static let newForDays = 7

    private(set) var progresses: [ListProgress] = []

    private let service: ListsService

    init(service: ListsService = .init()) {
        self.service = service
    }

    func load() async {
        guard let lists = try? await service.lists() else { return }
        let visits = service.visits()
        progresses = lists.map { ListProgress(list: $0, visits: visits) }
    }

    /// Newest first.
    var earned: [ListProgress] {
        progresses.filter(\.isComplete).sorted { ($0.earnedAt ?? .distantPast) > ($1.earnedAt ?? .distantPast) }
    }

    /// Closest to done first.
    var inProgress: [ListProgress] {
        progresses.filter { !$0.isComplete }.enumerated()
            .sorted { ($0.element.visitedCount, $1.offset) > ($1.element.visitedCount, $0.offset) }
            .map(\.element)
    }

    /// Profile's three: the earned badges, then the ones closest to done.
    var highlights: [ListProgress] {
        Array((earned + inProgress).prefix(3))
    }

    func isNew(_ progress: ListProgress, now: Date = .now) -> Bool {
        guard let earnedAt = progress.earnedAt else { return false }
        return now.timeIntervalSince(earnedAt) < Double(Self.newForDays) * 24 * 60 * 60
    }
}
