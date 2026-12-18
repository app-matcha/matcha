//
//  SampleScenarioTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct SampleScenarioTests {
    private let suiteName = "SampleScenarioTests.\(UUID().uuidString)"

    private func defaults(scenario: String?) throws -> UserDefaults {
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.set(scenario, forKey: SampleScenario.defaultsKey)
        return defaults
    }

    @Test func noArgumentMeansTheLiveServices() throws {
        #expect(SampleScenario.launchScenario(from: try defaults(scenario: nil)) == nil)
    }

    @Test func readsLaunchArgumentValue() throws {
        #expect(SampleScenario.launchScenario(from: try defaults(scenario: "homeError")) == .homeError)
    }

    @Test func unknownValueFallsBackToNormal() throws {
        #expect(SampleScenario.launchScenario(from: try defaults(scenario: "notAScenario")) == .normal)
    }
}
