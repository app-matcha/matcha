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

    /// False hides the grabber, such as while searching, when the sheet is a page of its own.
    var showsHandle = true
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content

    /// Rides on the map just above the sheet's top-right corner, such as the location button.
    @ViewBuilder let accessory: Accessory

    @State private var stop = Stop.halfway
    @State private var height = 0.0
    @State private var headerHeight = 0.0
    @State private var accessoryHeight = 0.0

    /// The tab bar and home indicator under the sheet, which its background runs behind.
    @State private var bottomInset = 0.0
    @GestureState private var dragOffset = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlEnabled

    /// How much content still shows under the header when lowered, so the lists never hide behind the map.
    @ScaledMetric(relativeTo: .body) private var loweredPeek = 120.0

    /// How far down the screen the halfway sheet starts.
    private let halfwayTop = 0.5
    private let pullToCollapse = 70.0
    private let spacing: CGFloat = .space300

    var body: some View {
        VStack(spacing: spacing) {
            VStack(spacing: 0) {
                if showsHandle { handle }
                header
                    .padding(.horizontal, .screenMargin)
            }
            .padding(.top, showsHandle ? CGFloat.zero : .space200)
            .padding(.bottom, .space100)
            .contentShape(.rect)
            .onGeometryChange(for: Double.self) { geometry in
                geometry.size.height
            } action: { newValue in
                headerHeight = newValue
            }
            .gesture(drag)

            ScrollView {
                content
                    // NOTE: scrollDisabled is inherited, so without this the shelves can't scroll sideways halfway.
                    .scrollDisabled(false)
                    .padding(.bottom, .space600)
            }
            .contentMargins(.bottom, max(0, keyboardHeight - bottomInset), for: .scrollContent)
            // NOTE: VoiceOver and Switch Control can't drag the sheet, so below expanded the list scrolls within the
            // part that shows; otherwise focus would land on rows off the bottom of the screen.
            .frame(maxHeight: usesAssistiveScrolling && stop != .expanded ? visibleContentHeight : .infinity)
            .scrollDisabled(stop != .expanded && !usesAssistiveScrolling)
            .scrollIndicators(.hidden)
            // Pulling the expanded list down past its top brings the sheet back halfway, like the system sheets do.
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top < -pullToCollapse
            } action: { _, pulled in
                if pulled, stop == .expanded { settle(on: .halfway) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background { background }
        // Expanded, the sheet stops at the safe area; this fills the status bar above it, moving with the sheet, so
        // no strip of map shows behind the clock.
        .background(alignment: .top) {
            Color.v2Bg
                .frame(height: 120)
                .offset(y: -96)
                .ignoresSafeArea(edges: .horizontal)
                .opacity(offset <= 0 ? 1 : 0)
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(UnevenRoundedRectangle(topLeadingRadius: cornerRadius, topTrailingRadius: cornerRadius))
        .overlay(alignment: .topTrailing) {
            if stop != .expanded {
                accessory
                    .onGeometryChange(for: Double.self) { geometry in
                        geometry.size.height
                    } action: { newValue in
                        accessoryHeight = newValue
                    }
                    .offset(y: -accessoryHeight - 12)
                    .padding(.trailing, .screenMargin)
            }
        }
        .gesture(drag, isEnabled: stop != .expanded)
        .offset(y: offset)
        .onGeometryChange(for: Double.self) { geometry in
            geometry.size.height
        } action: { newValue in
            height = newValue
        }
        .onGeometryChange(for: Double.self) { geometry in
            geometry.safeAreaInsets.bottom
        } action: { newValue in
            bottomInset = newValue
        }
        // Expanded, the map is hidden, so it keeps the halfway inset; otherwise it would refit the whole region into
        // the sliver above the sheet and zoom far out as the list rises.
        .onChange(
            of: height - position(of: stop == .expanded ? .halfway : stop) + bottomInset,
            initial: true
        ) { _, visible in
            visibleHeight = max(0, visible)
        }
        .onChange(of: isExpanded) { _, expanded in
            if expanded != (stop == .expanded) {
                withAnimation(animation) { stop = expanded ? .expanded : .halfway }
            }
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
                .frame(maxWidth: .infinity, minHeight: .minimumTapTarget)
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

    private var background: some View {
        UnevenRoundedRectangle(topLeadingRadius: cornerRadius, topTrailingRadius: cornerRadius)
            .fill(.v2Bg)
            // At the top the sheet meets the filled status bar, where a shadow would draw a line across.
            .shadow(color: .black.opacity(offset <= 0 ? 0 : 0.12), radius: 12, y: -2)
            .ignoresSafeArea(edges: [.bottom, .horizontal])
    }

    /// Square at the top, where the sheet meets the filled status bar and reads as one page; rounded below it.
    private var cornerRadius: CGFloat {
        offset <= 0 ? 0 : .radius600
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

    private var drag: some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($dragOffset) { value, state, _ in
                state = value.translation.height
            }
            .onEnded { value in
                // Settles on the stop nearest to where the sheet would land, so a flick carries it further.
                let landing = position(of: stop) + value.predictedEndTranslation.height
                let nearest =
                    [Stop.expanded, .halfway, .lowered]
                    .min { first, second in
                        abs(position(of: first) - landing) < abs(position(of: second) - landing)
                    } ?? stop
                settle(on: nearest)
            }
    }

    private func position(of stop: Stop) -> Double {
        switch stop {
        case .expanded: 0
        case .halfway: height * halfwayTop
        case .lowered: max(height * halfwayTop, height - headerHeight - spacing - loweredPeek)
        }
    }

    private func settle(on newStop: Stop) {
        withAnimation(animation) { stop = newStop }
        isExpanded = newStop == .expanded
    }

    private enum Stop {
        case lowered, halfway, expanded
    }
}
