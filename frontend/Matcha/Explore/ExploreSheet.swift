//
//  ExploreSheet.swift
//  Matcha
//

import SwiftUI

/// The pull-up sheet over the Explore map. Collapsed it leaves the map showing; expanded it covers it.
struct ExploreSheet<Header: View, Content: View, Accessory: View>: View {
    @Binding var isExpanded: Bool
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content
    /// Rides on the map just above the collapsed sheet's top-right corner, such as the location button.
    @ViewBuilder let accessory: Accessory

    @State private var height = 0.0
    @State private var accessoryHeight = 0.0
    @GestureState private var dragOffset = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How far down the screen the collapsed sheet starts.
    private let collapsedTop = 0.52

    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 12) {
                Button {
                    withAnimation(animation) { isExpanded.toggle() }
                } label: {
                    Capsule()
                        .fill(.v2Line)
                        .frame(width: 40, height: 5)
                        .frame(maxWidth: .infinity, minHeight: 24)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isExpanded
                        ? Text("Show map", comment: "Explore: sheet handle that lowers the list to show the map")
                        : Text("Show list", comment: "Explore: sheet handle that raises the list over the map")
                )
                header
                    .padding(.horizontal, .screenMargin)
            }
            .contentShape(.rect)
            .gesture(drag)

            ScrollView {
                content
                    .padding(.bottom, 24)
            }
            .scrollDisabled(!isExpanded)
            .scrollIndicators(.hidden)
            // Pulling the expanded list down past its top lowers the sheet, like the system sheets do.
            .onScrollGeometryChange(for: Bool.self) {
                $0.contentOffset.y + $0.contentInsets.top < -Self.pullToCollapse
            } action: { _, pulled in
                if pulled && isExpanded {
                    withAnimation(animation) { isExpanded = false }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                .fill(.v2Bg)
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                .ignoresSafeArea(edges: .bottom)
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24))
        .overlay(alignment: .topTrailing) {
            if !isExpanded {
                accessory
                    .onGeometryChange(for: Double.self) { $0.size.height } action: { accessoryHeight = $0 }
                    .offset(y: -accessoryHeight - 12)
                    .padding(.trailing, .screenMargin)
            }
        }
        .gesture(drag, isEnabled: !isExpanded)
        .offset(y: offset)
        .onGeometryChange(for: Double.self) { $0.size.height } action: { height = $0 }
    }

    private static let pullToCollapse = 70.0
    /// How far a slow drag has to go to switch, as a share of the distance between the two stops.
    private static let switchShare = 0.2

    private var collapsedOffset: Double { height * collapsedTop }

    private var restingOffset: Double {
        isExpanded ? 0 : collapsedOffset
    }

    /// Follows the finger between the two stops, and gives way only a little past them.
    private var offset: Double {
        let target = restingOffset + dragOffset
        if target < 0 { return target / 4 }
        if target > collapsedOffset { return collapsedOffset + (target - collapsedOffset) / 4 }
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
                // A flick goes by where it would land; a slow drag by how far it went.
                let predicted = value.predictedEndTranslation.height
                let travel = abs(predicted) > abs(value.translation.height) ? predicted : value.translation.height
                let threshold = collapsedOffset * Self.switchShare
                withAnimation(animation) {
                    if travel < -threshold {
                        isExpanded = true
                    } else if travel > threshold {
                        isExpanded = false
                    }
                }
            }
    }
}
