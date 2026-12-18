//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The pull-up sheet over the Explore map. It rests over the lower part of the map or expanded over the whole
/// screen, follows the finger, and settles on the stop nearest to where a drag or flick would land.
///
/// This holds the drag; `ExploreSheetSurface` is handed the resulting top edge, so that SwiftUI animates it.
struct ExploreSheet<Header: View, Content: View, Accessory: View>: View {
    /// True when the sheet covers the map.
    @Binding var isExpanded: Bool
    /// How much of the screen's bottom the resting sheet covers, for the map to keep its pins above.
    @Binding var mapBottomInset: Double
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

    @State private var position = ExploreSheetPosition()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ExploreSheetSurface(
            top: position.top(isExpanded: isExpanded),
            position: $position,
            isExpanded: $isExpanded.animation(animation),
            topInset: topInset,
            keyboardTop: keyboardTop,
            header: header,
            content: content,
            accessory: accessory
        )
        .onGeometryChange(for: Double.self) { $0.size.height } action: { position.height = $0 }
        // NOTE: fixed to the resting stop. Following the sheet as it rises would refit the map's region into a
        // sliver and zoom far out.
        .onGeometryChange(for: Double.self) {
            $0.size.height * (1 - ExploreSheetPosition.restingTopFraction) + $0.safeAreaInsets.bottom
        } action: {
            mapBottomInset = $0
        }
        // A drag still under the finger stops moving the sheet once it is sent to a stop.
        .onChange(of: isExpanded) {
            withAnimation(animation) { position.release() }
        }
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }
}
