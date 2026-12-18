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
        startingAt start: CGPoint? = nil,
        movesSheet: Bool = true
    ) {
        position.dragChanged(
            start: start ?? self.start,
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

    @Test func staysUnderTheFingerWhenCaughtPastAStop() {
        var position = makePosition()
        drag(&position, by: .zero, from: -20)
        #expect(position.top(isExpanded: true) == -20)

        drag(&position, by: .zero, from: 340, startingAt: CGPoint(x: 100, y: 500))
        #expect(position.top(isExpanded: false) == 340)
    }

    @Test func leavesASidewaysDragToTheShelf() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 40, height: -10))
        drag(&position, by: CGSize(width: 40, height: -200))

        #expect(position.top(isExpanded: false) == 300)
        let endsExpanded = position.endDrag(start: start, predictedTranslation: -900, isExpanded: false)
        #expect(!endsExpanded)
    }

    @Test func leavesADragOnTheExpandedListToTheList() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: 200), from: 0, movesSheet: false)

        #expect(position.top(isExpanded: true) == 0)
        let endsExpanded = position.endDrag(start: start, predictedTranslation: 900, isExpanded: true)
        #expect(endsExpanded)
    }

    @Test func aFlickCarriesToTheFarStop() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -40))
        let endsExpanded = position.endDrag(start: start, predictedTranslation: -400, isExpanded: false)
        #expect(endsExpanded)

        drag(&position, by: CGSize(width: 0, height: -40))
        let nextEndsExpanded = position.endDrag(start: start, predictedTranslation: -40, isExpanded: false)
        #expect(!nextEndsExpanded)
    }

    @Test func aCancelledDragSettlesOnTheNearestStop() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -200))
        let endsExpanded = position.endDrag(start: start, predictedTranslation: nil, isExpanded: false)
        #expect(endsExpanded)

        drag(&position, by: CGSize(width: 0, height: -100))
        let nextEndsExpanded = position.endDrag(start: start, predictedTranslation: nil, isExpanded: true)
        #expect(!nextEndsExpanded)
    }

    @Test func aReleasedDragNoLongerMovesTheSheet() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -100))
        position.release()
        drag(&position, by: CGSize(width: 0, height: 150))

        #expect(position.top(isExpanded: true) == 0)
        let endsExpanded = position.endDrag(start: start, predictedTranslation: 900, isExpanded: true)
        #expect(endsExpanded)
    }

    @Test func isDraggedFromTakingHoldUntilTheFingerLifts() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 40, height: -10))
        #expect(position.isDragged == false)
        _ = position.endDrag(start: start, predictedTranslation: nil, isExpanded: false)

        drag(&position, by: CGSize(width: 0, height: -40))
        #expect(position.isDragged)
        position.release()
        #expect(position.isDragged)
        _ = position.endDrag(start: start, predictedTranslation: nil, isExpanded: false)
        #expect(position.isDragged == false)
    }

    @Test func aNewTouchStartsANewDrag() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -100))
        position.release()
        drag(&position, by: CGSize(width: 0, height: 50), from: 0, startingAt: CGPoint(x: 100, y: 500))

        #expect(position.top(isExpanded: true) == 50)
    }

    @Test func aLateEndLeavesTheNextDragAlone() {
        var position = makePosition()
        let next = CGPoint(x: 100, y: 500)
        drag(&position, by: CGSize(width: 0, height: -100))
        drag(&position, by: CGSize(width: 0, height: -50), startingAt: next)

        let endsExpanded = position.endDrag(start: start, predictedTranslation: nil, isExpanded: true)
        #expect(endsExpanded)
        #expect(position.top(isExpanded: false) == 250)
    }

    @Test func endingADragReturnsTheSheetToItsStop() {
        var position = makePosition()
        drag(&position, by: CGSize(width: 0, height: -100))
        _ = position.endDrag(start: start, predictedTranslation: nil, isExpanded: false)

        #expect(position.top(isExpanded: false) == 300)
    }
}
