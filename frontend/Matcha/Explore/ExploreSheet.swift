//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The pull-up sheet over the Explore map. It rests halfway over the map or expanded over the whole screen, follows
/// the finger, and settles on the stop nearest to where a drag or flick would land.
///
/// This decides where the sheet's top edge should be; `ExploreSheetSurface` draws the sheet there.
struct ExploreSheet<Header: View, Content: View, Accessory: View>: View {
    /// True when the sheet covers the map; setting it false brings the sheet back halfway.
    @Binding var isExpanded: Bool
    /// How much of the screen the halfway sheet covers from the bottom, for the map to keep clear.
    @Binding var visibleHeight: Double
    /// Where the keyboard's top edge sits on screen, or infinity without one; the sheet keeps still and makes room
    /// for it under its content.
    let keyboardTop: Double
    /// The status bar's height. The sheet is laid out from the top of the screen, so expanded it covers the status
    /// bar with its own surface and keeps its header below it.
    let topInset: Double
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content
    /// Rides on the map just above the sheet's top-right corner, such as the location button.
    @ViewBuilder let accessory: Accessory

    private enum Stop {
        case halfway, expanded
    }

    private struct Drag {
        enum Role {
            /// Began sideways, so it belongs to a shelf under the finger and leaves the sheet where it is.
            case sideways
            /// Moves the sheet. `origin` is where its top edge was drawn as the drag began, which mid-animation is
            /// neither stop; `top` is where the drag has it now, before it gives way at the ends.
            case moving(origin: Double, top: Double)
            /// The sheet was sent to a stop while the finger was still down, by a tap on the search field say, so
            /// the rest of the drag no longer moves it.
            case released
        }

        /// Where the finger went down, which tells one drag from the next even if the first never reports its end.
        let start: CGPoint
        var role: Role
    }

    @State private var stop = Stop.halfway
    @State private var height = 0.0
    /// The tab bar and home indicator under the sheet, which its background runs behind.
    @State private var bottomInset = 0.0
    /// The drag that is on, if any.
    @State private var drag: Drag?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How far down the screen the resting sheet starts: high enough that the second shelf shows under the first,
    /// which says there is more to scroll to, and low enough to leave the map its pins.
    private let halfwayTop = 0.3

    var body: some View {
        ExploreSheetSurface(
            top: top,
            isExpanded: stop == .expanded,
            height: height,
            topInset: topInset,
            keyboardTop: keyboardTop,
            header: header,
            content: content,
            accessory: accessory,
            onSetExpanded: { settle(on: $0 ? .expanded : .halfway) },
            onDragChanged: { value, presentedTop in
                let translation = value.translation
                if drag?.start != value.startLocation {
                    // Starts from where the sheet is drawn, so catching it mid-animation stops it under the finger
                    // instead of jumping to the stop it was heading for.
                    let moving = Drag.Role.moving(origin: presentedTop, top: presentedTop + translation.height)
                    let isSideways = abs(translation.width) > abs(translation.height)
                    drag = Drag(start: value.startLocation, role: isSideways ? .sideways : moving)
                } else if case .moving(let origin, _)? = drag?.role {
                    drag?.role = .moving(origin: origin, top: origin + translation.height)
                }
            },
            onDragEnded: { value in
                // Settles on the stop nearest to where the sheet would land, so a flick carries it further.
                if case .moving(let origin, _)? = drag?.role {
                    settle(on: nearestStop(to: origin + value.predictedEndTranslation.height))
                }
                drag = nil
            },
            onDragCancelled: {
                if case .moving(_, let top)? = drag?.role { settle(on: nearestStop(to: top)) }
                drag = nil
            }
        )
        .onGeometryChange(for: Double.self) { $0.size.height } action: { height = $0 }
        .onGeometryChange(for: Double.self) { $0.safeAreaInsets.bottom } action: { bottomInset = $0 }
        // The map always keeps clear of the halfway sheet. Expanded, it's hidden; following the sheet there would
        // refit the whole region into a sliver and zoom far out as the list rises.
        .onChange(of: height - position(of: .halfway) + bottomInset, initial: true) { _, visible in
            visibleHeight = max(0, visible)
        }
        .onChange(of: isExpanded) { _, expanded in
            if expanded != (stop == .expanded) { settle(on: expanded ? .expanded : .halfway) }
        }
    }

    /// Follows the finger between the two stops, and gives way only a little past them.
    private var top: Double {
        let target = if case .moving(_, let top)? = drag?.role { top } else { position(of: stop) }
        let highest = position(of: .expanded)
        let lowest = position(of: .halfway)
        if target < highest { return highest + (target - highest) / 4 }
        if target > lowest { return lowest + (target - lowest) / 4 }
        return target
    }

    private func position(of stop: Stop) -> Double {
        switch stop {
        case .expanded: 0
        case .halfway: height * halfwayTop
        }
    }

    private func nearestStop(to top: Double) -> Stop {
        abs(position(of: .expanded) - top) < abs(position(of: .halfway) - top) ? .expanded : .halfway
    }

    private func settle(on newStop: Stop) {
        withAnimation(reduceMotion ? nil : .snappy) {
            stop = newStop
            drag?.role = .released
        }
        isExpanded = newStop == .expanded
    }
}
