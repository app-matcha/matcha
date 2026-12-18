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
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                .fill(.v2Bg)
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                .ignoresSafeArea(edges: .bottom)
        }
        .overlay(alignment: .topTrailing) {
            if !isExpanded {
                accessory
                    .onGeometryChange(for: Double.self) { $0.size.height } action: { accessoryHeight = $0 }
                    .offset(y: -accessoryHeight - 12)
                    .padding(.trailing, .screenMargin)
            }
        }
        .gesture(drag, isEnabled: !isExpanded)
        .offset(y: max(0, restingOffset + dragOffset))
        .onGeometryChange(for: Double.self) { $0.size.height } action: { height = $0 }
    }

    private var restingOffset: Double {
        isExpanded ? 0 : height * collapsedTop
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
                let distance = value.predictedEndTranslation.height
                withAnimation(animation) {
                    if distance < -80 {
                        isExpanded = true
                    } else if distance > 80 {
                        isExpanded = false
                    }
                }
            }
    }
}
