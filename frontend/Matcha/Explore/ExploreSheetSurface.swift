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
    /// A drag moved: how far, and where the sheet's top edge was drawn at that moment.
    let onDragChanged: (_ translation: CGSize, _ presentedTop: Double) -> Void
    /// A drag ended: how far it would travel if it kept its speed.
    let onDragEnded: (_ predictedTranslation: CGSize) -> Void
    let onDragCancelled: () -> Void

    @State private var headerHeight = 0.0
    /// Where the list's bottom edge sits on screen.
    @State private var listBottom = 0.0
    @GestureState private var isDragging = false
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlEnabled

    /// The last stretch below the top of the screen, over which the sheet turns from a card into a page.
    private let foldDistance = 96.0
    private let foldedHandleHeight = 8.0
    private let pullToCollapse = 70.0
    private let spacing = 12.0

    var animatableData: Double {
        get { top }
        set { top = newValue }
    }

    var body: some View {
        VStack(spacing: spacing) {
            VStack(spacing: 0) {
                ExploreSheetHandle(isExpanded: isExpanded, onSetExpanded: onSetExpanded)
                    .frame(height: ExploreSheetHandle.height + (foldedHandleHeight - ExploreSheetHandle.height) * fold)
                    .clipped()
                    .opacity(1 - fold)
                    .allowsHitTesting(!isExpanded)
                    .accessibilityHidden(isExpanded)
                header
                    .padding(.horizontal, .screenMargin)
            }
            .padding(.top, topInset * fold)
            .padding(.bottom, 4)
            .contentShape(.rect)
            .onGeometryChange(for: Double.self) { $0.size.height } action: { headerHeight = $0 }
            // Expanded, only the header moves the sheet; below that the whole sheet does, header included.
            .gesture(drag, isEnabled: isExpanded)

            ScrollView {
                content
                    // NOTE: scrollDisabled is inherited, so without this the shelves can't scroll sideways halfway.
                    .scrollDisabled(false)
                    .padding(.bottom, 24)
            }
            // Measured against the list's own edge, so the last row clears the keyboard wherever the list ends.
            .contentMargins(.bottom, max(0, listBottom - keyboardTop), for: .scrollContent)
            .onGeometryChange(for: Double.self) { $0.frame(in: .global).maxY } action: { listBottom = $0 }
            // NOTE: VoiceOver and Switch Control can't drag the sheet, so below expanded the list scrolls within the
            // part that shows; otherwise focus would land on rows off the bottom of the screen.
            .frame(maxHeight: usesAssistiveScrolling && !isExpanded ? visibleContentHeight : .infinity)
            .scrollDisabled(!isExpanded && !usesAssistiveScrolling)
            .scrollIndicators(.hidden)
            // Pulling the expanded list down past its top brings the sheet back halfway, like the system sheets do.
            .onScrollGeometryChange(for: Bool.self) {
                $0.contentOffset.y + $0.contentInsets.top < -pullToCollapse
            } action: { _, pulled in
                if pulled && isExpanded { onSetExpanded(false) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: cornerRadius, topTrailingRadius: cornerRadius)
                .fill(.v2Bg)
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                // NOTE: runs a sheet's height past the bottom rather than ignoring the bottom safe area. A view
                // only extends into a safe area it touches, so when the sheet springs or is pulled a little above
                // the top of the screen, its surface would let go of the tab bar's area and show the map there.
                .padding(.bottom, -height)
                .ignoresSafeArea(edges: .horizontal)
        }
        // The whole sheet takes touches, gaps included, so a drag on it never pans the map underneath.
        .contentShape(UnevenRoundedRectangle(topLeadingRadius: cornerRadius, topTrailingRadius: cornerRadius))
        .overlay(alignment: .topTrailing) {
            accessory
                // Rides just above the sheet's top edge.
                .alignmentGuide(.top) { $0[.bottom] + 12 }
                .padding(.trailing, .screenMargin)
                .opacity(1 - fold)
                .allowsHitTesting(!isExpanded)
                .accessibilityHidden(isExpanded)
        }
        // NOTE: simultaneous, so a pull that starts on a shelf still moves the sheet; as an ordinary gesture it
        // loses to the shelf's sideways scrolling and the sheet stays put.
        .simultaneousGesture(drag, isEnabled: !isExpanded)
        .accessibilityActions {
            if isExpanded {
                Button {
                    onSetExpanded(false)
                } label: {
                    Text("Show map", comment: "Explore: sheet handle that lowers the list to show the map")
                }
            }
        }
        .offset(y: top)
        // NOTE: a drag the system cancels never ends, so the sheet would stay where it was dropped. This waits a
        // turn so that a drag that did end is handled first, with its flick.
        .onChange(of: isDragging) { _, dragging in
            if !dragging {
                Task { @MainActor in onDragCancelled() }
            }
        }
    }

    /// 0 while the sheet is a card over the map, rising to 1 as its top edge reaches the top of the screen.
    private var fold: Double {
        1 - min(1, max(0, top / foldDistance))
    }

    private var cornerRadius: Double {
        24 * (1 - fold)
    }

    private var usesAssistiveScrolling: Bool {
        voiceOverEnabled || switchControlEnabled
    }

    private var visibleContentHeight: Double {
        max(0, height - top - headerHeight - spacing)
    }

    private var drag: some Gesture {
        // NOTE: measured on screen; in the sheet's own space a drag moves the very thing it's measured against.
        DragGesture(minimumDistance: 12, coordinateSpace: .global)
            .updating($isDragging) { _, state, _ in
                state = true
            }
            .onChanged { onDragChanged($0.translation, top) }
            .onEnded { onDragEnded($0.predictedEndTranslation) }
    }
}
