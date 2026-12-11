//
//  SwipeDeck.swift
//  Matcha
//

import SwiftUI

struct SwipeDeck: View {
    let cards: [Restaurant]
    /// Gets the card that was on top when the swipe started, which may be gone by the end of the fly-out.
    let onSwipe: (SwipeAction, Restaurant.ID) -> Void
    let onOpen: (Restaurant) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGSize = .zero
    @State private var size: CGSize = .zero
    @State private var photoIndex = 0

    private let likeThreshold = 0.35
    private let saveThreshold = 0.25
    private let flickVelocity = 800.0
    private let stampStart = 0.15
    private let maxTilt = 12.0

    private var horizontalProgress: Double {
        size.width > 0 ? offset.width / size.width : 0
    }

    private var verticalProgress: Double {
        size.height > 0 ? -offset.height / size.height : 0
    }

    var body: some View {
        // NOTE: while a card is touched, iOS stops extending ignoresSafeArea backgrounds, so a full-bleed photo
        // shrank and rescaled mid-drag. The deck runs under the top bars instead and the photo has a fixed size.
        // swiftlint:disable:next geometry_reader
        GeometryReader { proxy in
            let insets = proxy.safeAreaInsets
            deck(
                topInset: insets.top,
                photoSize: CGSize(width: proxy.size.width, height: proxy.size.height + insets.top + insets.bottom)
            )
            .ignoresSafeArea(edges: .top)
        }
    }

    private func accessibilityLabel(for restaurant: Restaurant) -> String {
        [
            restaurant.name,
            restaurant.category.map { String(localized: $0.title) },
            restaurant.distance?.formatted(.measurement(width: .abbreviated, usage: .asProvided)),
            restaurant.tasteFit.map {
                String(
                    localized: "\($0)% your taste",
                    comment: "Taste match percent on Restaurant detail and in Home card VoiceOver"
                )
            }
        ]
        .compactMap(\.self)
        .joined(separator: ", ")
    }

    private func deck(topInset: CGFloat, photoSize: CGSize) -> some View {
        ZStack {
            ForEach(cards.prefix(2).reversed()) { restaurant in
                let isTop = restaurant.id == cards.first?.id
                Button {
                    onOpen(restaurant)
                } label: {
                    FeaturedRestaurantCard(
                        restaurant: restaurant,
                        topInset: topInset,
                        photoSize: photoSize,
                        photoIndex: isTop ? photoIndex : 0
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
                            like: stampOpacity(horizontalProgress, threshold: likeThreshold),
                            skip: stampOpacity(-horizontalProgress, threshold: likeThreshold),
                            save: stampOpacity(verticalProgress, threshold: saveThreshold)
                        )
                    }
                }
                .visualEffect { [offset, tilt, nextCardScale, reduceMotion] content, _ in
                    // NOTE: offset and rotation as layout modifiers drop the safe area, so the photo would shrink
                    // to the safe area mid-drag. visualEffect moves the rendered card only.
                    content
                        .offset(isTop && !reduceMotion ? offset : .zero)
                        .rotationEffect(.degrees(isTop && !reduceMotion ? tilt : 0), anchor: .bottom)
                        .scaleEffect(isTop || reduceMotion ? 1 : nextCardScale)
                }
                .highPriorityGesture(drag, including: isTop ? .all : .subviews)
                .allowsHitTesting(isTop)
                .accessibilityHidden(!isTop)
                .accessibilityLabel(Text(verbatim: accessibilityLabel(for: restaurant)))
                .accessibilityAction(named: Text("Like", comment: "Home card: VoiceOver action")) { commit(.like) }
                .accessibilityAction(named: Text("Skip", comment: "Home card: VoiceOver action")) { commit(.skip) }
                .accessibilityAction(named: Text("Save", comment: "Home card: VoiceOver action")) { commit(.save) }
                .accessibilityAction(named: Text("Open", comment: "Home card: VoiceOver action that shows details")) {
                    onOpen(restaurant)
                }
                .transition(.opacity)
            }
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
        .onChange(of: cards.first?.id) { photoIndex = 0 }
        .sensoryFeedback(.impact(weight: .light), trigger: cards.count) { old, new in new < old }
    }

    private var tilt: Double {
        min(max(horizontalProgress / likeThreshold * maxTilt, -maxTilt), maxTilt)
    }

    private var nextCardScale: Double {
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

    private func commit(_ action: SwipeAction) {
        guard let restaurantID = cards.first?.id else { return }
        guard !reduceMotion else {
            offset = .zero
            withAnimation(.easeInOut(duration: 0.2)) { onSwipe(action, restaurantID) }
            return
        }
        let target = switch action {
        case .like: CGSize(width: size.width * 1.5, height: offset.height)
        case .skip: CGSize(width: -size.width * 1.5, height: offset.height)
        case .save: CGSize(width: offset.width, height: -size.height * 1.5)
        }
        withAnimation(.easeOut(duration: 0.25)) {
            offset = target
        } completion: {
            withAnimation(.spring(duration: 0.35, bounce: 0.15)) { onSwipe(action, restaurantID) }
            offset = .zero
        }
    }

    private struct Stamps: View {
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
            .padding(40)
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
    SwipeDeck(cards: SampleData.restaurants, onSwipe: { _, _ in }, onOpen: { _ in })
}

#Preview("Dark") {
    SwipeDeck(cards: SampleData.restaurants, onSwipe: { _, _ in }, onOpen: { _ in })
        .preferredColorScheme(.dark)
}
