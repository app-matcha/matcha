//
//  ExploreSheetPositionTests.swift
//  MatchaTests
//

import CoreGraphics
import Testing
@testable import Matcha

struct ExploreSheetPositionTests {
    private let start = CGPoint(x: 100, y: 400)

    private func makePosition() -> ExploreSheetPosition {
        ExploreSheetPosition(height: 1000)
    }

    private func drag(
        _ position: inout ExploreSheetPosition,
        by translation: CGSize,
        from presentedTop: Double = 300,
        movesSheet: Bool = true
    ) {
        position.dragChanged(
            start: start,
            translation: translation,
            presentedTop: presentedTop,
            movesSheet: movesSheet
        )
    }

    @Test func restsAtItsStops() {
        let position = makePosition()

        #expect(position.top(isExpanded: false) == 300)
        #expect(position.top(isExpanded: true) == 0)
    }

    @Test func followsTheFingerBetweenTheStops() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -20))
        drag(&position, by: CGSize(width: 5, height: -100))

        #expect(position.top(isExpanded: false) == 200)
    }

    @Test func givesWayALittlePastEitherStop() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -400))
        #expect(position.top(isExpanded: false) == -25)

        drag(&position, by: CGSize(width: 0, height: 200))
        #expect(position.top(isExpanded: false) == 350)
    }

    @Test func startsFromWhereTheSheetIsDrawn() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: 30), from: 120)

        #expect(position.top(isExpanded: true) == 150)
    }

    @Test func leavesASidewaysDragToTheShelf() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 40, height: -10))
        drag(&position, by: CGSize(width: 40, height: -200))

        #expect(position.top(isExpanded: false) == 300)
        #expect(position.endsExpanded(predictedTranslation: -900) == nil)
    }

    @Test func leavesADragOnTheExpandedListToTheList() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: 200), from: 0, movesSheet: false)

        #expect(position.top(isExpanded: true) == 0)
        #expect(position.endsExpanded(predictedTranslation: 900) == nil)
    }

    @Test func aFlickCarriesToTheFarStop() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -40))

        #expect(position.endsExpanded(predictedTranslation: -400) == true)
        #expect(position.endsExpanded(predictedTranslation: -40) == false)
    }

    @Test func aCancelledDragSettlesOnTheNearestStop() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -200))
        #expect(position.endsExpanded(predictedTranslation: nil) == true)

        drag(&position, by: CGSize(width: 0, height: -100))
        #expect(position.endsExpanded(predictedTranslation: nil) == false)
    }

    @Test func aReleasedDragNoLongerMovesTheSheet() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -100))
        position.release()
        drag(&position, by: CGSize(width: 0, height: 150))

        #expect(position.top(isExpanded: true) == 0)
        #expect(position.endsExpanded(predictedTranslation: 900) == nil)
    }

    @Test func aNewTouchStartsANewDrag() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -100))
        position.release()
        position.dragChanged(
            start: CGPoint(x: 100, y: 500),
            translation: CGSize(width: 0, height: 50),
            presentedTop: 0,
            movesSheet: true
        )

        #expect(position.top(isExpanded: true) == 50)
    }

    @Test func endingADragReturnsTheSheetToItsStop() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -100))
        position.endDrag()

        #expect(position.drag == nil)
        #expect(position.top(isExpanded: false) == 300)
    }
}
