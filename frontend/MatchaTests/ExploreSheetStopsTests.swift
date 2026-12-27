//
//  ExploreSheetStopsTests.swift
//  MatchaTests
//

import Testing

@testable import Matcha

struct ExploreSheetStopsTests {
    private let height = 600.0

    private var restingTop: Double {
        ExploreSheetStops.restingTop(height: height)
    }

    @Test func followsTheFingerBetweenTheStops() {
        #expect(ExploreSheetStops.top(isRaised: false, translation: -50, height: height) == restingTop - 50)
        #expect(ExploreSheetStops.top(isRaised: true, translation: 50, height: height) == 50)
    }

    @Test func neverLeavesTheStops() {
        #expect(ExploreSheetStops.top(isRaised: false, translation: 100, height: height) == restingTop)
        #expect(ExploreSheetStops.top(isRaised: true, translation: -100, height: height) == 0)
    }

    @Test(arguments: [(-200.0, true), (-30, false), (100, false)])
    func restingSheetSettlesOnTheNearestStop(drag: (predicted: Double, isRaised: Bool)) {
        #expect(
            ExploreSheetStops.isRaised(after: drag.predicted, isRaised: false, height: height) == drag.isRaised
        )
    }

    @Test(arguments: [(200.0, false), (30, true), (-100, true)])
    func raisedSheetSettlesOnTheNearestStop(drag: (predicted: Double, isRaised: Bool)) {
        #expect(
            ExploreSheetStops.isRaised(after: drag.predicted, isRaised: true, height: height) == drag.isRaised
        )
    }
}
