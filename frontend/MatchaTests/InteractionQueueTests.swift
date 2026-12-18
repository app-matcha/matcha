//
//  InteractionQueueTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct InteractionQueueTests {
    private let service = ScriptedInteractionsService()
    private let queue: InteractionQueue

    init() {
        queue = InteractionQueue(service: service) { _ in .zero }
    }

    @Test func sendsInTheOrderQueued() async {
        queue.enqueue(.save("r1"))
        queue.enqueue(.unsave("r1"))
        queue.enqueue(.reject("r2"))
        await queue.waitUntilIdle()

        #expect(service.sent == [.save("r1"), .unsave("r1"), .reject("r2")])
    }

    @Test func retriesALostConnectionBeforeSendingTheNext() async {
        service.failures = [URLError(.notConnectedToInternet), URLError(.timedOut)]

        queue.enqueue(.save("r1"))
        queue.enqueue(.unsave("r1"))
        await queue.waitUntilIdle()

        #expect(service.attempts == [.save("r1"), .save("r1"), .save("r1"), .unsave("r1")])
        #expect(service.sent == [.save("r1"), .unsave("r1")])
    }

    @Test(arguments: [500, 503, 408, 429])
    func retriesWhatTheServerMayAcceptLater(status: Int) async {
        service.failures = [APIProblem(status: status)]

        queue.enqueue(.reject("r1"))
        await queue.waitUntilIdle()

        #expect(service.sent == [.reject("r1")])
    }

    @Test(arguments: [400, 404, 422])
    func dropsWhatTheServerRefusesAndGoesOn(status: Int) async {
        service.failures = [APIProblem(status: status)]

        queue.enqueue(.save("gone"))
        queue.enqueue(.save("r2"))
        await queue.waitUntilIdle()

        #expect(service.attempts == [.save("gone"), .save("r2")])
        #expect(service.sent == [.save("r2")])
    }

    @Test func backoffDoublesUpToAMinute() {
        let delays = (1...8).map(InteractionQueue.backoff)

        #expect(delays == [1, 2, 4, 8, 16, 32, 60, 60].map { Duration.seconds($0) })
    }
}
