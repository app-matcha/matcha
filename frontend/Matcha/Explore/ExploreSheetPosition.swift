//
//  ExploreSheetPosition.swift
//  Matcha
//

import CoreGraphics

/// Where the top edge of Explore's sheet belongs: at one of its two stops, or under a finger.
nonisolated struct ExploreSheetPosition {
    var height: Double
    private(set) var drag: Drag?

    init(height: Double = 0) {
        self.height = height
    }

    var restingTop: Double {
        height * Self.restingTopFraction
    }

    /// True from when a drag takes hold of the sheet until the finger lifts, even if the sheet is sent to a stop
    /// in between.
    var isDragged: Bool {
        switch drag?.role {
        case .moving, .released: true
        case .ignored, nil: false
        }
    }

    /// How far down the screen the resting sheet starts: high enough that the second shelf shows under the first,
    /// low enough to leave the map its pins.
    static let restingTopFraction = 0.3
    /// Past either stop the sheet moves this many times less than the finger.
    private static let resistance = 4.0

    /// The top edge, measured from the top of the screen. It follows the finger between the stops and gives way
    /// only a little past them.
    func top(isExpanded: Bool) -> Double {
        guard case .moving(_, let top)? = drag?.role else { return isExpanded ? 0 : restingTop }
        if top < 0 { return top / Self.resistance }
        if top > restingTop { return restingTop + (top - restingTop) / Self.resistance }
        return top
    }

    /// Moves the sheet with the drag that began at `start`, or leaves the drag to what is under the finger.
    ///
    /// - Parameters:
    ///   - start: Where the finger went down.
    ///   - translation: How far the finger has moved since.
    ///   - presentedTop: Where the top edge is drawn now. A drag starts from there, so catching the sheet
    ///     mid-animation stops it under the finger.
    ///   - movesSheet: False where a drag belongs to what is under the finger, such as the expanded list.
    mutating func dragChanged(start: CGPoint, translation: CGSize, presentedTop: Double, movesSheet: Bool) {
        if drag?.start != start {
            let isSideways = abs(translation.width) > abs(translation.height)
            let origin = undrawn(presentedTop)
            let moving = DragRole.moving(origin: origin, top: origin + translation.height)
            drag = Drag(start: start, role: movesSheet && !isSideways ? moving : .ignored)
        } else if case .moving(let origin, _)? = drag?.role {
            drag?.role = .moving(origin: origin, top: origin + translation.height)
        }
    }

    /// Ends the drag that began at `start`.
    ///
    /// - Parameters:
    ///   - start: Where the finger went down.
    ///   - predictedTranslation: How far the drag would travel if it kept its speed, so a flick carries the sheet
    ///     to the far stop; nil for a drag that was cancelled, which settles from where it is.
    ///   - isExpanded: Whether the sheet was expanded before the drag.
    /// - Returns: Whether the sheet ends expanded, which is `isExpanded` if this drag didn't move it.
    mutating func endDrag(start: CGPoint, predictedTranslation: Double?, isExpanded: Bool) -> Bool {
        // NOTE: a cancelled drag reports late, when the next one may have begun.
        guard let drag, drag.start == start else { return isExpanded }
        self.drag = nil
        guard case .moving(let origin, let top) = drag.role else { return isExpanded }
        let landing = predictedTranslation.map { origin + $0 } ?? top
        return landing < restingTop / 2
    }

    /// The sheet is going to a stop: a drag that is still on stops moving it.
    mutating func release() {
        if case .moving? = drag?.role { drag?.role = .released }
    }

    /// The top edge a drag would need for the sheet to be drawn at `top`: the reverse of the give past the stops,
    /// so a sheet caught while it springs back from past a stop stays under the finger.
    private func undrawn(_ top: Double) -> Double {
        if top < 0 { return top * Self.resistance }
        if top > restingTop { return restingTop + (top - restingTop) * Self.resistance }
        return top
    }

    enum DragRole {
        /// Leaves the sheet where it is: the drag began sideways or on the expanded list, which scrolls.
        case ignored
        /// Moves the sheet. `origin` is where its top edge was as the drag began, which mid-animation is neither
        /// stop; `top` is where the drag has it, before it gives way at the ends.
        case moving(origin: Double, top: Double)
        /// Had hold of the sheet until it was sent to a stop with the finger still down.
        case released
    }

    struct Drag {
        /// Where the finger went down, which tells one drag from another.
        let start: CGPoint
        var role: DragRole
    }
}
