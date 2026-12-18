//
//  InteractionQueue.swift
//  Matcha
//

import Foundation
import OSLog

/// Sends swipes, undos, rejections, saves and unsaves one at a time, in the order they happened, so an undo never
/// reaches the server before its swipe. A write that fails for a reason that can pass, such as no connection or a
/// server error, is retried with a growing delay; one the server refuses is dropped and logged.
final class InteractionQueue {
    private let service: any InteractionsService
    private let retryDelay: (_ attempt: Int) -> Duration
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "interactions")
    private var pending: [Interaction] = []
    private var worker: Task<Void, Never>?

    /// `retryDelay` gets the number of failed attempts so far, from 1.
    init(
        service: any InteractionsService,
        retryDelay: @escaping (_ attempt: Int) -> Duration = InteractionQueue.backoff
    ) {
        self.service = service
        self.retryDelay = retryDelay
    }

    /// 1, 2, 4, 8, 16, 32, then 60 seconds.
    nonisolated static func backoff(attempt: Int) -> Duration {
        .seconds(min(60, 1 << min(attempt - 1, 6)))
    }

    func enqueue(_ interaction: Interaction) {
        pending.append(interaction)
        guard worker == nil else { return }
        worker = Task { await drain() }
    }

    /// Returns once every write queued so far is sent or dropped.
    func waitUntilIdle() async {
        await worker?.value
    }

    private func drain() async {
        while let next = pending.first {
            await send(next)
            pending.removeFirst()
        }
        worker = nil
    }

    private func send(_ interaction: Interaction) async {
        let name = String(describing: interaction)
        var attempt = 0
        while true {
            do {
                try await perform(interaction)
                return
            } catch let problem as APIProblem where problem.isPermanent {
                logger.error("Dropped \(name): the server refused it with \(problem.status)")
                return
            } catch {
                attempt += 1
                let delay = retryDelay(attempt)
                logger.warning("Retrying \(name) after attempt \(attempt): \(error.localizedDescription)")
                do {
                    try await Task.sleep(for: delay)
                } catch {
                    return
                }
            }
        }
    }

    private func perform(_ interaction: Interaction) async throws {
        switch interaction {
        case .swipe(let swipe):
            try await service.record(swipe)
        case .undoSwipe(let id):
            try await service.undo(swipeID: id)
        case .reject(let id):
            try await service.reject(id)
        case .save(let id):
            try await service.save(id)
        case .unsave(let id):
            try await service.unsave(id)
        }
    }
}
