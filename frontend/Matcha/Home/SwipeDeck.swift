//
//  SwipeDeck.swift
//  Matcha
//

import SwiftUI

struct SwipeDeck: View {
    let cards: [Restaurant]
    /// Set by the action bar; the deck flies the top card out the same way as a swipe, then clears it.
    @Binding var pendingAction: SwipeAction?
    /// Gets the card that was on top when the swipe started.
    let onSwipe: (SwipeAction, Restaurant.ID) -> Void
    let onOpen: (Restaurant) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGSize = .zero
    /// Where the deck sits between the bars, and the full screen its cards fill.
    @State private var slot: CGRect = .zero
    @State private var screen: CGRect = .zero
    @State private var photoIndex = 0
    @State private var isFlyingOut = false
    @AccessibilityFocusState private var focusedCardID: Restaurant.ID?
    /// Set by a VoiceOver action, so focus follows to the card that comes up rather than getting lost.
    @State private var focusesNextCard = false

    private let likeThreshold = 0.35
    private let saveThreshold = 0.25
    private let flickVelocity = 800.0
    private let stampStart = 0.15
    private let maxTilt = 12.0
    /// Cards drawn under the top one, so their first photos are loaded before they come up.
    private let depth = 3

    private var size: CGSize { screen.size }

    private var insets: EdgeInsets {
        guard !slot.isEmpty, !screen.isEmpty else { return EdgeInsets() }
        return EdgeInsets(
            top: max(slot.minY - screen.minY, 0),
            leading: 0,
            bottom: max(screen.maxY - slot.maxY, 0),
            trailing: 0
        )
    }

    private var horizontalProgress: Double {
        size.width > 0 ? offset.width / size.width : 0
    }

    private var verticalProgress: Double {
        size.height > 0 ? -offset.height / size.height : 0
    }

    var body: some View {
        // NOTE: every card fills the screen and pads its text by the bars' insets, so a dragged card and the one
        // under it stay full bleed; a photo that only ran under the bars by ignoring the safe area got cut to the
        // card's frame mid-swipe. The deck keeps its place in the layout, so banners and toasts laid over it stay
        // clear of the bars, and the insets are the gap between that place and the screen. Not a `Color`: a colour
        // used as a view runs into the safe area by itself, which made the slot the whole screen.
        VStack { Spacer(minLength: 0) }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onGeometryChange(for: CGRect.self) { geometry in
                geometry.frame(in: .global)
            } action: { newValue in
                slot = newValue
            }
            .overlay {
                // NOTE: measured inside ignoresSafeArea, where the frame is the full screen; outside it reads the slot.
                deck(insets: insets)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onGeometryChange(for: CGRect.self) { geometry in
                        geometry.frame(in: .global)
                    } action: { newValue in
                        screen = newValue
                    }
                    .ignoresSafeArea()
            }
            .onChange(of: cards.first?.id) {
                photoIndex = 0
                if focusesNextCard {
                    focusesNextCard = false
                    focusedCardID = cards.first?.id
                }
            }
            .onChange(of: pendingAction) {
                guard let pendingAction else { return }
                self.pendingAction = nil
                commit(pendingAction)
            }
            .task(id: cards.prefix(depth).map(\.id)) {
                // NOTE: every photo of the cards in reach, so paging through a card or swiping to the next never waits.
                PhotoLoader.shared.prefetch(cards.prefix(depth).flatMap(\.photoURLs))
            }
            .sensoryFeedback(.impact(weight: .light), trigger: cards.count) { old, new in new < old }
    }

    private func deck(insets: EdgeInsets) -> some View {
        ZStack {
            ForEach(cards.prefix(depth).reversed()) { restaurant in
                let isTop = restaurant.id == cards.first?.id
                Button {
                    onOpen(restaurant)
                } label: {
                    FeaturedRestaurantCard(
                        restaurant: restaurant,
                        photoIndex: isTop ? photoIndex : 0,
                        insets: insets
                    )
                }
                .buttonStyle(.plain)
                .overlay {
                    if isTop, restaurant.photoCount > 1 {
                        PhotoTapZones(index: $photoIndex, count: restaurant.photoCount)
                    }
                }
                .overlay {
                    if isTop {
                        Stamps(
                            insets: insets,
                            like: stampOpacity(horizontalProgress, threshold: likeThreshold),
                            skip: stampOpacity(-horizontalProgress, threshold: likeThreshold),
                            save: stampOpacity(verticalProgress, threshold: saveThreshold)
                        )
                    }
                }
                .visualEffect { [offset, tilt, nextCardScale, reduceMotion] content, _ in
                    content
                        .offset(isTop ? offset : .zero)
                        .rotationEffect(.degrees(isTop && !reduceMotion ? tilt : 0), anchor: .bottom)
                        .scaleEffect(isTop || reduceMotion ? 1 : nextCardScale)
                }
                .highPriorityGesture(drag, including: isTop ? .all : .subviews)
                .allowsHitTesting(isTop && !isFlyingOut)
                .accessibilityHidden(!isTop)
                .modifier(
                    DeckCardAccessibility(
                        restaurant: restaurant,
                        photoIndex: isTop ? $photoIndex : .constant(0),
                        focusedCardID: $focusedCardID,
                        onSwipe: commitFromAccessibility,
                        onOpen: { onOpen(restaurant) }
                    )
                )
                .transition(.opacity)
            }
        }
    }

    private var tilt: Double {
        min(max(horizontalProgress / likeThreshold * maxTilt, -maxTilt), maxTilt)
    }

    private var nextCardScale: Double {
        guard !isFlyingOut else { return 1 }
        let progress = max(abs(horizontalProgress) / likeThreshold, verticalProgress / saveThreshold)
        return 0.95 + 0.05 * min(max(progress, 0), 1)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { offset = $0.translation }
            .onEnded { value in
                let width = size.width
                let height = size.height
                if value.translation.width > width * likeThreshold || value.velocity.width > flickVelocity {
                    commit(.like)
                } else if value.translation.width < -width * likeThreshold || value.velocity.width < -flickVelocity {
                    commit(.skip)
                } else if -value.translation.height > height * saveThreshold {
                    commit(.save)
                } else {
                    withAnimation(.spring(duration: 0.35, bounce: 0.15)) { offset = .zero }
                }
            }
    }

    private func stampOpacity(_ progress: Double, threshold: Double) -> Double {
        min(max((progress - stampStart) / (threshold - stampStart), 0), 1)
    }

    private func commitFromAccessibility(_ action: SwipeAction) {
        focusesNextCard = true
        commit(action)
    }

    private func commit(_ action: SwipeAction) {
        guard let restaurantID = cards.first?.id, !isFlyingOut else { return }
        announce(action)
        guard !reduceMotion else {
            withAnimation(.easeInOut(duration: 0.2)) { onSwipe(action, restaurantID) }
            offset = .zero
            return
        }
        let target =
            switch action {
            case .like: CGSize(width: size.width * 1.5, height: offset.height)
            case .skip: CGSize(width: -size.width * 1.5, height: offset.height)
            case .save: CGSize(width: offset.width, height: -size.height * 1.5)
            }
        withAnimation(.easeOut(duration: 0.25)) {
            offset = target
            isFlyingOut = true
        } completion: {
            // NOTE: the next card is already full size underneath, so it takes the top without any motion of its own.
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                onSwipe(action, restaurantID)
                offset = .zero
                isFlyingOut = false
            }
        }
    }

    /// A save is announced by its toast.
    private func announce(_ action: SwipeAction) {
        let message: String? =
            switch action {
            case .like: String(localized: "Liked", comment: "Home: VoiceOver announcement after liking the top card")
            case .skip:
                String(localized: "Skipped", comment: "Home: VoiceOver announcement after skipping the top card")
            case .save: nil
            }
        if let message {
            AccessibilityNotification.Announcement(message).post()
        }
    }

    private struct Stamps: View {
        let insets: EdgeInsets
        let like: Double
        let skip: Double
        let save: Double

        var body: some View {
            ZStack {
                Stamp(title: Text("LIKE", comment: "Home card: stamp, dragging right"), color: .v2Primary, angle: -12)
                    .opacity(like)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                Stamp(title: Text("SKIP", comment: "Home card: stamp while dragging left"), color: .v2On, angle: 12)
                    .opacity(skip)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                Stamp(title: Text("SAVE", comment: "Home card: stamp while dragging up"), color: .v2Sky, angle: 0)
                    .opacity(save)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.top, insets.top + 48)
            .padding(.bottom, insets.bottom + 48)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private struct Stamp: View {
        let title: Text
        let color: Color
        let angle: Double

        var body: some View {
            title
                .font(.matchaTitle)
                .tracking(2)
                .foregroundStyle(color)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(color, lineWidth: 4) }
                .rotationEffect(.degrees(angle))
        }
    }
}

#Preview("Light") {
    SwipeDeck(cards: SampleData.restaurants, pendingAction: .constant(nil), onSwipe: { _, _ in }, onOpen: { _ in })
}

#Preview("Dark") {
    SwipeDeck(cards: SampleData.restaurants, pendingAction: .constant(nil), onSwipe: { _, _ in }, onOpen: { _ in })
        .preferredColorScheme(.dark)
}
