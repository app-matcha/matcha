//
//  SampleScenarioTests.swift
//  MatchaTests
//

import Testing

@testable import Matcha

// NOTE: these read names, not UserDefaults: the scheme's `-sampleScenario` launch argument sits in the argument
// domain of every UserDefaults, the test host's too, and would win over any value a test sets.
@MainActor
struct SampleScenarioTests {
    @Test func noArgumentMeansTheLiveServices() {
        #expect(SampleScenario.launchScenario(named: nil) == nil)
    }

    @Test func readsLaunchArgumentValue() {
        #expect(SampleScenario.launchScenario(named: "homeError") == .homeError)
    }

    @Test func unknownValueFallsBackToNormal() {
        #expect(SampleScenario.launchScenario(named: "notAScenario") == .normal)
    }
}
