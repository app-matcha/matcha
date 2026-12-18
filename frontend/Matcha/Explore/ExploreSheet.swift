//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The pull-up sheet over the Explore map. It rests at three heights: lowered with the top of its content still
/// peeking over the tab bar, halfway over the map, or expanded over the whole map. It follows the finger and
/// settles on the stop nearest to where a drag or flick would land.
struct ExploreSheet<Header: View, Content: View, Accessory: View>: View {
    /// True when the sheet covers the map; setting it false brings the sheet back halfway.
    @Binding var isExpanded: Bool
    /// How much of the sheet shows above the bottom of the screen at its current stop, for the map to keep clear.
    @Binding var visibleHeight: Double
    /// How far the keyboard reaches up the screen; the sheet keeps still and makes room for it under its content.
    let keyboardHeight: Double
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content
    /// Rides on the map just above the sheet's top-right corner, such as the location button.
    @ViewBuilder let accessory: Accessory

    private enum Stop {
        case lowered, halfway, expanded
    }

    @State private var stop = Stop.halfway
    /// True once the sheet has finished rising to the top, and false as soon as it starts down: the status bar
    /// fill and square corners follow this rather than the stop, which changes before the sheet has moved.
    @State private var hasArrivedAtTop = false
    @State private var height = 0.0
    @State private var headerHeight = 0.0
    /// The tab bar and home indicator under the sheet, which its background runs behind.
    @State private var bottomInset = 0.0
    @GestureState private var dragOffset = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlEnabled

    /// How far down the screen the halfway sheet starts.
    private let halfwayTop = 0.5
    private let pullToCollapse = 70.0
    private let spacing = 12.0
    /// How much content still shows under the header when lowered, so the lists never hide behind the map.
    @ScaledMetric(relativeTo: .body) private var loweredPeek = 120.0

    var body: some View {
        VStack(spacing: spacing) {
            VStack(spacing: 0) {
                // Expanded, the sheet is a page of its own, so the grabber folds away; pulling the list down past
                // its top lowers it, and VoiceOver gets the same as an action below. It stays in place rather than
                // leaving, so nothing around it jumps as it goes.
                handle
                    .opacity(stop == .expanded ? 0 : 1)
                    .frame(height: stop == .expanded ? 8 : nil, alignment: .top)
                    .clipped()
                    .allowsHitTesting(stop != .expanded)
                    .accessibilityHidden(stop == .expanded)
                header
                    .padding(.horizontal, .screenMargin)
            }
            .padding(.bottom, 4)
            .contentShape(.rect)
            .onGeometryChange(for: Double.self) { $0.size.height } action: { headerHeight = $0 }
            .gesture(drag)

            ScrollView {
                content
                    // NOTE: scrollDisabled is inherited, so without this the shelves can't scroll sideways halfway.
                    .scrollDisabled(false)
                    .padding(.bottom, 24)
            }
            .contentMargins(.bottom, max(0, keyboardHeight - bottomInset), for: .scrollContent)
            // NOTE: VoiceOver and Switch Control can't drag the sheet, so below expanded the list scrolls within the
            // part that shows; otherwise focus would land on rows off the bottom of the screen.
            .frame(maxHeight: usesAssistiveScrolling && stop != .expanded ? visibleContentHeight : .infinity)
            .scrollDisabled(stop != .expanded && !usesAssistiveScrolling)
            .scrollIndicators(.hidden)
            // Pulling the expanded list down past its top brings the sheet back halfway, like the system sheets do.
            .onScrollGeometryChange(for: Bool.self) {
                $0.contentOffset.y + $0.contentInsets.top < -pullToCollapse
            } action: { _, pulled in
                if pulled && stop == .expanded { settle(on: .halfway) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: cornerRadius, topTrailingRadius: cornerRadius)
                .fill(.v2Bg)
                // At the top the sheet meets the filled status bar, where a shadow would draw a line across.
                .shadow(color: .black.opacity(isFilled ? 0 : 0.12), radius: 12, y: -2)
                .ignoresSafeArea(edges: [.bottom, .horizontal])
        }
        // Expanded, the sheet stops at the safe area; this fills the status bar above it, moving with the sheet, so
        // no strip of map shows behind the clock.
        .background(alignment: .top) {
            Color.v2Bg
                .frame(height: 120)
                .offset(y: -96)
                .ignoresSafeArea(edges: .horizontal)
                .opacity(isFilled ? 1 : 0)
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(UnevenRoundedRectangle(topLeadingRadius: cornerRadius, topTrailingRadius: cornerRadius))
        .overlay(alignment: .topTrailing) {
            accessory
                // Sits just above the sheet's top edge, with no size to measure first.
                .alignmentGuide(.top) { $0[.bottom] + 12 }
                .padding(.trailing, .screenMargin)
                .opacity(stop == .expanded ? 0 : 1)
                .allowsHitTesting(stop != .expanded)
                .accessibilityHidden(stop == .expanded)
        }
        .gesture(drag, isEnabled: stop != .expanded)
        .accessibilityActions {
            if stop == .expanded {
                Button {
                    settle(on: .halfway)
                } label: {
                    Text("Show map", comment: "Explore: sheet handle that lowers the list to show the map")
                }
            }
        }
        .offset(y: offset)
        .onGeometryChange(for: Double.self) { $0.size.height } action: { height = $0 }
        .onGeometryChange(for: Double.self) { $0.safeAreaInsets.bottom } action: { bottomInset = $0 }
        // Expanded, the map is hidden, so it keeps the halfway inset; otherwise it would refit the whole region into
        // the sliver above the sheet and zoom far out as the list rises.
        .onChange(
            of: height - position(of: stop == .expanded ? .halfway : stop) + bottomInset,
            initial: true
        ) { _, visible in
            visibleHeight = max(0, visible)
        }
        .onChange(of: isExpanded) { _, expanded in
            if expanded != (stop == .expanded) { move(to: expanded ? .expanded : .halfway) }
        }
    }

    /// The grabber: tapping it raises or lowers the sheet, and VoiceOver can adjust it to any stop.
    private var handle: some View {
        Button {
            settle(on: stop == .expanded ? .halfway : .expanded)
        } label: {
            Capsule()
                .fill(.v2Line)
                .frame(width: 40, height: 5)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            stop == .expanded
                ? Text("Show map", comment: "Explore: sheet handle that lowers the list to show the map")
                : Text("Show list", comment: "Explore: sheet handle that raises the list over the map")
        )
        .accessibilityValue(stopName)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: settle(on: stop == .lowered ? .halfway : .expanded)
            case .decrement: settle(on: stop == .expanded ? .halfway : .lowered)
            @unknown default: break
            }
        }
    }

    /// Whether the status bar above the sheet is filled, which happens only while it rests at the top.
    private var isFilled: Bool {
        hasArrivedAtTop && dragOffset <= 0
    }

    /// Square at the top, where the sheet meets the filled status bar and reads as one page; rounded below it.
    private var cornerRadius: Double {
        isFilled ? 0 : 24
    }

    private var usesAssistiveScrolling: Bool {
        voiceOverEnabled || switchControlEnabled
    }

    private var visibleContentHeight: Double {
        max(0, height - position(of: stop) - headerHeight - spacing)
    }

    private var stopName: Text {
        switch stop {
        case .lowered:
            Text("Lowered", comment: "Explore: VoiceOver value of the sheet handle when the list is lowered")
        case .halfway:
            Text("Halfway", comment: "Explore: VoiceOver value of the sheet handle when the list is halfway up")
        case .expanded:
            Text("Expanded", comment: "Explore: VoiceOver value of the sheet handle when the list covers the map")
        }
    }

    private func position(of stop: Stop) -> Double {
        switch stop {
        case .expanded: 0
        case .halfway: height * halfwayTop
        case .lowered: max(height * halfwayTop, height - headerHeight - spacing - loweredPeek)
        }
    }

    /// Follows the finger between the highest and lowest stops, and gives way only a little past them.
    private var offset: Double {
        let target = position(of: stop) + dragOffset
        let lowest = position(of: .lowered)
        if target < 0 { return target / 4 }
        if target > lowest { return lowest + (target - lowest) / 4 }
        return target
    }

    private var animation: Animation? {
        reduceMotion ? nil : .snappy
    }

    private func settle(on newStop: Stop) {
        move(to: newStop)
        isExpanded = newStop == .expanded
    }

    private func move(to newStop: Stop) {
        if newStop != .expanded { hasArrivedAtTop = false }
        withAnimation(animation, completionCriteria: .logicallyComplete) {
            stop = newStop
        } completion: {
            // Fades in rather than popping, since the spring settles a moment after the sheet looks still.
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) { hasArrivedAtTop = stop == .expanded }
        }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($dragOffset) { value, state, _ in
                state = value.translation.height
            }
            .onEnded { value in
                // Settles on the stop nearest to where the sheet would land, so a flick carries it further.
                let landing = position(of: stop) + value.predictedEndTranslation.height
                let nearest = [Stop.expanded, .halfway, .lowered].min {
                    abs(position(of: $0) - landing) < abs(position(of: $1) - landing)
                } ?? stop
                settle(on: nearest)
            }
    }
}
