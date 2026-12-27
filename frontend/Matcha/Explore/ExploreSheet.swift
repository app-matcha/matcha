//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The sheet of lists over the Explore map. It rests partway up or raised to the top of its space, and only slides
/// between the two: its shape and layout never change.
///
/// The system's sheet would cover the tab bar, so this one is a view of its own.
struct ExploreSheet<Content: View, Accessory: View>: View {
    @Binding var isRaised: Bool
    @ViewBuilder let content: Content
    /// Rides on the map just above the resting sheet's top-right corner, such as the location button.
    @ViewBuilder let accessory: Accessory

    /// Where the raised sheet sits on screen.
    @State private var frame = CGRect.zero
    @State private var scrollPosition = ScrollPosition(edge: .top)
    @State private var isScrollingByHand = false
    @GestureState(resetTransaction: Transaction(animation: .snappy)) private var drag: ExploreSheetDrag?
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pullToLower = 70.0

    var body: some View {
        VStack(spacing: 0) {
            ExploreSheetHandle(isRaised: isRaised) { setRaised(!isRaised) }
            ScrollView {
                content
                    // NOTE: scrollDisabled is inherited, so without this the shelves can't scroll sideways while the
                    // sheet rests.
                    .scrollDisabled(false)
                    .padding(.bottom, .space600)
            }
            .scrollPosition($scrollPosition)
            .scrollDisabled(!isRaised && !usesAssistiveScrolling)
            .scrollIndicators(.hidden)
            // NOTE: VoiceOver and Switch Control can't drag the sheet, so while it rests the list scrolls within the
            // part that shows; otherwise focus would land on rows off the bottom of the screen.
            .padding(.bottom, usesAssistiveScrolling && !isRaised ? restingTop : 0)
            .onScrollPhaseChange { _, phase in isScrollingByHand = phase == .interacting }
            // Only a pull by hand lowers the sheet; a list that bounces past its top on its own doesn't.
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top < -pullToLower
            } action: { _, isPulledPastTop in
                if isPulledPastTop, isRaised, isScrollingByHand { setRaised(false) }
            }
        }
        // NOTE: the drag runs alongside what is under the finger, so a card it began on would still open when the
        // finger lifts.
        .disabled(drag?.movesSheet == true)
        .background {
            shape
                .fill(.v2Bg)
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                .ignoresSafeArea(edges: .bottom)
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(shape)
        // NOTE: simultaneous, because an ordinary gesture loses to the shelves' sideways scrolling.
        .simultaneousGesture(sheetDrag)
        // After the gesture, so a touch on the accessory doesn't drag the sheet.
        .overlay(alignment: .topTrailing) {
            accessory
                .alignmentGuide(.top) { [gap = CGFloat.space300] dimensions in dimensions[.bottom] + gap }
                .padding(.trailing, .screenMargin)
                .opacity(isRaised ? 0 : 1)
                .allowsHitTesting(!isRaised)
                .accessibilityHidden(isRaised)
        }
        .offset(y: ExploreSheetStops.top(isRaised: isRaised, translation: translation, height: frame.height))
        .onGeometryChange(for: CGRect.self) { geometry in
            geometry.frame(in: .global)
        } action: { newFrame in
            frame = newFrame
        }
        .onChange(of: drag) { oldDrag, newDrag in
            // Also reached when the system cancels a drag, which never calls the gesture's onEnded.
            guard newDrag == nil, let oldDrag, oldDrag.movesSheet else { return }
            setRaised(
                ExploreSheetStops.isRaised(
                    after: oldDrag.predictedTranslation,
                    isRaised: isRaised,
                    height: frame.height
                )
            )
        }
        .transaction { transaction in
            if reduceMotion { transaction.animation = nil }
        }
        .onChange(of: isRaised) {
            // Resting, the list can't scroll, so it starts from its top.
            if !isRaised { scrollPosition.scrollTo(edge: .top) }
        }
    }

    private var restingTop: Double {
        ExploreSheetStops.restingTop(height: frame.height)
    }

    private var translation: Double {
        guard let drag, drag.movesSheet else { return 0 }
        return drag.translation
    }

    private var shape: UnevenRoundedRectangle {
        .rect(topLeadingRadius: .radius600, topTrailingRadius: .radius600)
    }

    private var usesAssistiveScrolling: Bool {
        voiceOverEnabled || switchControlEnabled
    }

    private var sheetDrag: some Gesture {
        // NOTE: measured on screen; in the sheet's own space a drag moves the very thing it's measured against.
        DragGesture(minimumDistance: 12, coordinateSpace: .global)
            .updating($drag) { value, drag, _ in
                if drag == nil {
                    // Raised, the list scrolls, so only the handle moves the sheet.
                    let isOnHandle = value.startLocation.y < frame.minY + ExploreSheetHandle.height
                    drag = ExploreSheetDrag(value, isOnSheet: !isRaised || isOnHandle)
                } else {
                    drag?.update(value)
                }
            }
    }

    private func setRaised(_ raised: Bool) {
        withAnimation(.snappy) { isRaised = raised }
    }
}

#if DEBUG
    #Preview("Light") {
        @Previewable @State var isRaised = false
        ExploreSheet(isRaised: $isRaised) {
            PlaceResultList(places: SampleData.lists[1].places)
        } accessory: {
            Image(systemName: "location")
                .accessibilityHidden(true)
        }
        .background(.v2Subtle)
        .sampleEnvironment()
    }
#endif
