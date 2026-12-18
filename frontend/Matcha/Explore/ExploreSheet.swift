//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The pull-up sheet over the Explore map. It rests at three heights: lowered to just its search field, halfway
/// with the lists peeking over the map, or expanded over the whole map. It follows the finger and settles on the
/// stop nearest to where a drag or flick would land.
struct ExploreSheet<Header: View, Content: View, Accessory: View>: View {
    /// True when the sheet covers the map; setting it false brings the sheet back halfway.
    @Binding var isExpanded: Bool

    /// How much of the sheet shows above the bottom safe area at its current stop, for the map to keep clear.
    @Binding var visibleHeight: Double
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content

    /// Rides on the map just above the sheet's top-right corner, such as the location button.
    @ViewBuilder let accessory: Accessory

    @State private var stop = Stop.halfway
    @State private var height = 0.0
    @State private var headerHeight = 0.0
    @State private var accessoryHeight = 0.0
    @GestureState private var dragOffset = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlEnabled

    /// How far down the screen the halfway sheet starts.
    private let halfwayTop = 0.5
    private let pullToCollapse = 70.0
    private let spacing: CGFloat = .space300

    var body: some View {
        VStack(spacing: spacing) {
            VStack(spacing: 0) {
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
                header
                    .padding(.horizontal, .screenMargin)
            }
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
            // NOTE: VoiceOver and Switch Control can't drag the sheet, so below expanded the list scrolls within the
            // part that shows; otherwise focus would land on rows off the bottom of the screen.
            .frame(maxHeight: usesAssistiveScrolling && stop == .halfway ? visibleContentHeight : .infinity)
            .scrollDisabled(stop != .expanded && !usesAssistiveScrolling)
            .accessibilityHidden(stop == .lowered)
            // Lowered, only the search field shows; the lists would otherwise peek through the tab bar.
            .opacity(stop == .lowered && dragOffset == 0 ? 0 : 1)
            .scrollIndicators(.hidden)
            // Pulling the expanded list down past its top brings the sheet back halfway, like the system sheets do.
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top < -pullToCollapse
            } action: { _, pulled in
                if pulled, stop == .expanded { settle(on: .halfway) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                .fill(.v2Bg)
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                .ignoresSafeArea(edges: [.bottom, .horizontal])
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24))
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
        .onChange(of: height - position(of: stop), initial: true) { _, visible in
            visibleHeight = max(0, visible)
        }
        .onChange(of: isExpanded) { _, expanded in
            if expanded != (stop == .expanded) {
                withAnimation(animation) { stop = expanded ? .expanded : .halfway }
            }
        }
    }

    private var usesAssistiveScrolling: Bool {
        voiceOverEnabled || switchControlEnabled
    }

    private var visibleContentHeight: Double {
        max(0, height - position(of: .halfway) - headerHeight - spacing)
    }

    private var stopName: Text {
        switch stop {
        case .lowered:
            Text("Lowered", comment: "Explore: VoiceOver value of the sheet handle when only search shows")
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
        case .lowered: max(height * halfwayTop, height - headerHeight)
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
