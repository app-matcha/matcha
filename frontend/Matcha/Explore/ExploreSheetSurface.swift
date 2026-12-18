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
    /// `position`'s top edge, passed on its own so that SwiftUI animates it.
    var top: Double
    @Binding var position: ExploreSheetPosition
    /// True when the sheet covers the whole map, which is when its list scrolls by hand.
    @Binding var isExpanded: Bool
    let topInset: Double
    /// Where the keyboard's top edge sits on screen, or infinity without one.
    let keyboardTop: Double
    let header: Header
    let content: Content
    let accessory: Accessory

    @State private var searchBarHeight = 0.0
    @State private var scrollPosition = ScrollPosition(edge: .top)
    @State private var isScrollingByHand = false
    @GestureState private var dragStart: CGPoint?
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The last stretch below the top of the screen, over which the sheet turns from a card into a page.
    private let foldDistance = 96.0
    /// What is left of the grabber's row when expanded: the gap between the status bar and the search field.
    private let foldedHandleHeight: CGFloat = .space200
    private let restingCornerRadius: CGFloat = .radius600
    private let headerBottomPadding: CGFloat = .space100
    private let pullToCollapse = 70.0
    private let spacing: CGFloat = .space300

    var animatableData: Double {
        get { top }
        set { top = newValue }
    }

    var body: some View {
        VStack(spacing: spacing) {
            VStack(spacing: 0) {
                ExploreSheetHandle { isExpanded = true }
                    // A drag that began on the grabber doesn't also tap it.
                    .disabled(position.isDragged)
                    .frame(height: handleHeight)
                    .clipped()
                    .opacity(1 - fold)
                    .allowsHitTesting(!isExpanded)
                    .accessibilityHidden(isExpanded)
                header
                    .padding(.horizontal, .screenMargin)
                    .onGeometryChange(for: Double.self) { geometry in
                        geometry.size.height
                    } action: { height in
                        searchBarHeight = height
                    }
            }
            .padding(.top, topInset * fold)
            .padding(.bottom, headerBottomPadding)

            ScrollView {
                content
                    // NOTE: scrollDisabled is inherited, so without this the shelves can't scroll sideways while the
                    // sheet rests.
                    .scrollDisabled(false)
                    // NOTE: the sheet's drag runs alongside what is under the finger, so a card the drag began on
                    // would still open when the finger lifts.
                    .disabled(position.isDragged)
                    .padding(.bottom, .space600)
            }
            .scrollPosition($scrollPosition)
            // The list ends at the sheet's bottom edge, which the keyboard covers from `keyboardTop` down.
            // NOTE: measured from where the sheet is going, not from `top`. The sheet's height shifts a little with
            // this margin, so following `top` through an animation lays the sheet out again on every frame.
            .contentMargins(.bottom, max(0, position.height + restingOrDraggedTop - keyboardTop), for: .scrollContent)
            // NOTE: VoiceOver and Switch Control can't drag the sheet, so while it rests the list scrolls within the
            // part that shows; otherwise focus would land on rows off the bottom of the screen.
            .frame(maxHeight: usesAssistiveScrolling && !isExpanded ? visibleContentHeight : .infinity)
            .scrollDisabled(!isExpanded && !usesAssistiveScrolling)
            .scrollIndicators(.hidden)
            .onScrollPhaseChange { _, phase in isScrollingByHand = phase == .interacting }
            // Pulling the expanded list down past its top lowers the sheet, like the system sheets do. A list that
            // bounces past its top on its own doesn't.
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top < -pullToCollapse
            } action: { _, isPulledPastTop in
                if isPulledPastTop, isExpanded, isScrollingByHand { isExpanded = false }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            shape
                .fill(.v2Bg)
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                // NOTE: runs a sheet's height past the bottom rather than ignoring the bottom safe area: a view only
                // fills a safe area it touches, so a sheet sprung above the top would bare the map under the tab bar.
                .padding(.bottom, -position.height)
                .ignoresSafeArea(edges: .horizontal)
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(shape)
        // NOTE: one gesture, always on, alongside whatever is under the finger: an ordinary one loses to the shelves'
        // sideways scrolling, and one toggled as the sheet expands can be swapped in the middle of a touch.
        .simultaneousGesture(sheetDrag)
        // After the gesture, so a touch on the accessory is its own and doesn't drag the sheet.
        .overlay(alignment: .topTrailing) {
            accessory
                .alignmentGuide(.top) { $0[.bottom] + spacing }
                .padding(.trailing, .screenMargin)
                .opacity(1 - fold)
                .allowsHitTesting(!isExpanded)
                .accessibilityHidden(isExpanded)
        }
        .accessibilityActions {
            if isExpanded {
                Button {
                    isExpanded = false
                } label: {
                    Text("Show map", comment: "Explore: VoiceOver action that lowers the list to show the map")
                }
            }
        }
        .offset(y: top)
        .onGeometryChange(for: Double.self) { geometry in
            geometry.size.height
        } action: { height in
            position.height = height
        }
        .onChange(of: isExpanded) {
            // A drag still under the finger stops moving the sheet once it is sent to a stop.
            withAnimation(animation) { position.release() }
            // Resting, the list can't scroll, so it starts from its top.
            if !isExpanded { scrollPosition.scrollTo(edge: .top) }
        }
        // NOTE: a drag the system cancels never ends, so the sheet would stay where it was dropped. This waits a
        // turn so that a drag that did end is handled first, with its flick.
        .onChange(of: dragStart) { start, newStart in
            if let start, newStart == nil {
                Task { @MainActor in endDrag(start: start, predictedTranslation: nil) }
            }
        }
    }

    /// 0 while the sheet is a card over the map, rising to 1 as its top edge reaches the top of the screen.
    private var fold: Double {
        1 - min(1, max(0, top / foldDistance))
    }

    /// The top edge without the animation: the stop the sheet is at or going to, or the finger's place in a drag.
    private var restingOrDraggedTop: Double {
        position.top(isExpanded: isExpanded)
    }

    private var handleHeight: Double {
        ExploreSheetHandle.height + (foldedHandleHeight - ExploreSheetHandle.height) * fold
    }

    private var headerHeight: Double {
        topInset * fold + handleHeight + searchBarHeight + headerBottomPadding
    }

    private var shape: UnevenRoundedRectangle {
        let radius: CGFloat = restingCornerRadius * (1 - fold)
        return .rect(topLeadingRadius: radius, topTrailingRadius: radius)
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }

    private var usesAssistiveScrolling: Bool {
        voiceOverEnabled || switchControlEnabled
    }

    private var visibleContentHeight: Double {
        max(0, position.height - top - headerHeight - spacing)
    }

    private var sheetDrag: some Gesture {
        // NOTE: measured on screen; in the sheet's own space a drag moves the very thing it's measured against.
        DragGesture(minimumDistance: 12, coordinateSpace: .global)
            .updating($dragStart) { drag, start, _ in
                start = drag.startLocation
            }
            .onChanged { drag in
                // Expanded, the list scrolls, so only the header and the gap under it move the sheet.
                let startsOnHeader = drag.startLocation.y < top + headerHeight + spacing
                position.dragChanged(
                    start: drag.startLocation,
                    translation: drag.translation,
                    presentedTop: top,
                    movesSheet: !isExpanded || startsOnHeader
                )
            }
            .onEnded { endDrag(start: $0.startLocation, predictedTranslation: $0.predictedEndTranslation.height) }
    }

    private func endDrag(start: CGPoint, predictedTranslation: Double?) {
        // Animated even when the sheet goes back to the stop it left.
        withAnimation(animation) {
            isExpanded = position.endDrag(
                start: start,
                predictedTranslation: predictedTranslation,
                isExpanded: isExpanded
            )
        }
    }
}
