//
//  BadgesViewModel.swift
//  Matcha
//

import Foundation
import OSLog

@MainActor @Observable final class BadgesViewModel {
    private(set) var phase = Phase.loading
    private(set) var progresses: [ListProgress] = []

    private let service: any ListsService
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "badges")
    private var celebrated: Set<PlaceList.ID>

    init(service: any ListsService, defaults: UserDefaults = .standard) {
        self.service = service
        self.defaults = defaults
        celebrated = Set(defaults.stringArray(forKey: Self.celebratedKey) ?? [])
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

    /// How long an earned badge keeps its NEW tag.
    static let newForDays = 7
    static let celebratedKey = "celebratedBadges"

    /// A failure keeps the badges already shown; with none, the screen shows the error with Try Again.
    func load() async {
        if phase == .failed { phase = .loading }
        do {
            let lists = try await service.lists()
            let visits = service.visits(now: .now, calendar: .current)
            progresses = lists.map { ListProgress(list: $0, visits: visits) }
            phase = .loaded
        } catch {
            guard !Task.isCancelled else { return }
            logger.error("Couldn’t load the badges: \(error.localizedDescription)")
            if phase != .loaded { phase = .failed }
        }
    }

    func isNew(_ progress: ListProgress, now: Date = .now) -> Bool {
        guard let earnedAt = progress.earnedAt else { return false }
        return now.timeIntervalSince(earnedAt) < Double(Self.newForDays) * 24 * 60 * 60
    }

    /// Says whether opening this badge plays the celebration: only the first time, while it's new.
    /// Records the opening, so the next one shows the badge without it.
    func opensCelebration(_ progress: ListProgress, now: Date = .now) -> Bool {
        guard isNew(progress, now: now), celebrated.insert(progress.id).inserted else { return false }
        defaults.set(celebrated.sorted(), forKey: Self.celebratedKey)
        return true
    }

    enum Phase {
        case loading, failed, loaded
    }
}
