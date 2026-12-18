//
//  ExploreSheetSurface.swift
//  Matcha
//

import SwiftUI

/// Explore's sheet drawn with its top edge at `top`, measured from the top of the screen.
///
/// `top` is the only thing that moves. The grabber folding away, the corners squaring off, the header dropping
/// below the status bar and the location button fading are all worked out from it on every frame, so they can't
/// fall out of step with the sheet, whether it is animating, dragged or caught mid-move.
struct ExploreSheetSurface<Header: View, Content: View, Accessory: View>: View, Animatable {
    var top: Double
    /// True when the sheet rests over the whole map, which is when its list scrolls.
    let isExpanded: Bool
    /// The sheet's full height, for how much of the list shows below the top edge.
    let height: Double
    let topInset: Double
    /// Where the keyboard's top edge sits on screen, or infinity without one.
    let keyboardTop: Double
    let header: Header
    let content: Content
    let accessory: Accessory
    let onSetExpanded: (Bool) -> Void
    /// A drag moved. `presentedTop` is where the sheet's top edge was drawn at that moment, and `movesSheet` is
    /// false for a drag that belongs to the expanded list.
    let onDragChanged: (_ start: CGPoint, _ translation: CGSize, _ presentedTop: Double, _ movesSheet: Bool) -> Void
    /// A drag ended. `predictedTranslation` is how far it would travel if it kept its speed, or nil if the system
    /// cancelled it.
    let onDragEnded: (_ start: CGPoint, _ predictedTranslation: Double?) -> Void

    @State private var searchBarHeight = 0.0
    /// Where the list's bottom edge sits on screen when the sheet is expanded.
    @State private var expandedListBottom = 0.0
    @State private var scrollPosition = ScrollPosition(edge: .top)
    @State private var isScrollingByHand = false
    /// Where the finger of the drag that is on went down.
    @GestureState private var dragStart: CGPoint?
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlEnabled

    /// The last stretch below the top of the screen, over which the sheet turns from a card into a page.
    private let foldDistance = 96.0
    /// What is left of the grabber's row when expanded: the gap between the status bar and the search field.
    private let foldedHandleHeight = 8.0
    private let restingCornerRadius = 24.0
    private let headerBottomPadding = 4.0
    private let pullToCollapse = 70.0
    private let spacing = 12.0

    var animatableData: Double {
        get { top }
        set { top = newValue }
    }

    var body: some View {
        VStack(spacing: spacing) {
            VStack(spacing: 0) {
                ExploreSheetHandle { onSetExpanded(true) }
                    .frame(height: handleHeight)
                    .clipped()
                    .opacity(1 - fold)
                    .allowsHitTesting(!isExpanded)
                    .accessibilityHidden(isExpanded)
                header
                    .padding(.horizontal, .screenMargin)
                    .onGeometryChange(for: Double.self) { $0.size.height } action: { searchBarHeight = $0 }
            }
            .padding(.top, topInset * fold)
            .padding(.bottom, headerBottomPadding)

            ScrollView {
                content
                    // NOTE: scrollDisabled is inherited, so without this the shelves can't scroll sideways while the
                    // sheet rests.
                    .scrollDisabled(false)
                    .padding(.bottom, 24)
            }
            .scrollPosition($scrollPosition)
            // Measured against the list's own edge, so the last row clears the keyboard wherever the list ends.
            .contentMargins(.bottom, max(0, expandedListBottom + top - keyboardTop), for: .scrollContent)
            // NOTE: `top` is taken out, so this changes with the layout and not on every frame the sheet moves.
            .onGeometryChange(for: Double.self) { ($0.frame(in: .global).maxY - top).rounded() } action: {
                expandedListBottom = $0
            }
            // NOTE: VoiceOver and Switch Control can't drag the sheet, so while it rests the list scrolls within the
            // part that shows; otherwise focus would land on rows off the bottom of the screen.
            .frame(maxHeight: usesAssistiveScrolling && !isExpanded ? visibleContentHeight : .infinity)
            .scrollDisabled(!isExpanded && !usesAssistiveScrolling)
            .scrollIndicators(.hidden)
            .onScrollPhaseChange { _, phase in isScrollingByHand = phase == .interacting }
            // Pulling the expanded list down past its top lowers the sheet, like the system sheets do. A list that
            // bounces past its top on its own doesn't.
            .onScrollGeometryChange(for: Bool.self) {
                $0.contentOffset.y + $0.contentInsets.top < -pullToCollapse
            } action: { _, isPulledPastTop in
                if isPulledPastTop && isExpanded && isScrollingByHand { onSetExpanded(false) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            shape
                .fill(.v2Bg)
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                // NOTE: runs a sheet's height past the bottom rather than ignoring the bottom safe area. A view
                // only extends into a safe area it touches, so when the sheet springs or is pulled a little above
                // the top of the screen, its surface would let go of the tab bar's area and show the map there.
                .padding(.bottom, -height)
                .ignoresSafeArea(edges: .horizontal)
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(shape)
        .overlay(alignment: .topTrailing) {
            accessory
                .alignmentGuide(.top) { $0[.bottom] + spacing }
                .padding(.trailing, .screenMargin)
                .opacity(1 - fold)
                .allowsHitTesting(!isExpanded)
                .accessibilityHidden(isExpanded)
        }
        // NOTE: one gesture that is always on, alongside whatever is under the finger. As an ordinary gesture it
        // loses to the shelves' sideways scrolling, and one that turns on or off as the sheet expands can be
        // swapped in the middle of a touch.
        .simultaneousGesture(sheetDrag)
        .accessibilityActions {
            if isExpanded {
                Button {
                    onSetExpanded(false)
                } label: {
                    Text("Show map", comment: "Explore: VoiceOver action that lowers the list to show the map")
                }
            }
        }
        .offset(y: top)
        .onChange(of: isExpanded) {
            // Resting, the list can't scroll, so it starts from its top.
            if !isExpanded { scrollPosition.scrollTo(edge: .top) }
        }
        // NOTE: a drag the system cancels never ends, so the sheet would stay where it was dropped. This waits a
        // turn so that a drag that did end is handled first, with its flick.
        .onChange(of: dragStart) { start, newStart in
            if let start, newStart == nil {
                Task { @MainActor in onDragEnded(start, nil) }
            }
        }
    }

    /// 0 while the sheet is a card over the map, rising to 1 as its top edge reaches the top of the screen.
    private var fold: Double {
        1 - min(1, max(0, top / foldDistance))
    }

    private var handleHeight: Double {
        ExploreSheetHandle.height + (foldedHandleHeight - ExploreSheetHandle.height) * fold
    }

    private var headerHeight: Double {
        topInset * fold + handleHeight + searchBarHeight + headerBottomPadding
    }

    private var shape: UnevenRoundedRectangle {
        let radius = restingCornerRadius * (1 - fold)
        return UnevenRoundedRectangle(topLeadingRadius: radius, topTrailingRadius: radius)
    }

    private var usesAssistiveScrolling: Bool {
        voiceOverEnabled || switchControlEnabled
    }

    private var visibleContentHeight: Double {
        max(0, height - top - headerHeight - spacing)
    }

    private var sheetDrag: some Gesture {
        // NOTE: measured on screen; in the sheet's own space a drag moves the very thing it's measured against.
        DragGesture(minimumDistance: 12, coordinateSpace: .global)
            .updating($dragStart) { drag, start, _ in
                start = drag.startLocation
            }
            .onChanged { drag in
                // Expanded, the list scrolls, so only the header moves the sheet.
                let startsOnHeader = drag.startLocation.y < top + headerHeight
                onDragChanged(drag.startLocation, drag.translation, top, !isExpanded || startsOnHeader)
            }
            .onEnded { onDragEnded($0.startLocation, $0.predictedEndTranslation.height) }
    }
}
