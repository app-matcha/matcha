//
//  BadgeEarnedView.swift
//  Matcha
//

import SwiftUI

/// The moment a list is finished: each place flies into the ring, the coin unlocks with confetti, then spins.
/// Without `celebrates`, it opens on the finished badge, with no "New badge" banner or success haptic.
struct BadgeEarnedView: View {
    let progress: ListProgress
    let celebrates: Bool

    /// Where "View badges" goes once the coin has flown off; without it, the button just closes the screen.
    var viewBadges: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    @Environment(\.photoLoader) private var photoLoader
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @AccessibilityFocusState private var isTitleFocused: Bool
    @State private var share: BadgeShare?
    @State private var timeline = BadgeUnlockTimeline()
    @State private var dragStart: Double?
    @State private var flips = 0
    @State private var isLeaving = false
    @State private var isSkipped = false
    @State private var coinFrame: CGRect?

    private let coinSize = 196.0
    private let orbit = 156.0
    private let storyDrop = 252.0

    var body: some View {
        NavigationStack {
            screen
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .tint(.v2Text)
                    }
                    if !timeline.isSettled {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                isSkipped = true
                            } label: {
                                Text("Skip", comment: "Badge earned: button that skips the animation")
                            }
                            .tint(.v2Text)
                        }
                    }
                }
                .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        }
    }

    private var screen: some View {
        ViewThatFits(in: .vertical) {
            content
            ScrollView { content }
                .scrollBounceBehavior(.basedOnSize)
        }
        .opacity(isLeaving ? 0 : 1)
        .animation(.easeIn(duration: 0.25), value: isLeaving)
        .overlay(alignment: .topLeading) {
            if isLeaving, let coinFrame {
                BadgeFlight(badge: progress.list.badge, engraving: progress.engraving, angle: timeline.angle)
                    .frame(width: coinFrame.width, height: coinFrame.height)
                    .position(x: coinFrame.midX, y: coinFrame.midY)
            }
        }
        .coordinateSpace(.named(Self.screenSpace))
        .padding(.bottom, .space300)
        .background(.v2Bg)
        .sensoryFeedback(.impact(weight: .light), trigger: timeline.filled) { old, new in new == old + 1 }
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
        .sensoryFeedback(.success, trigger: timeline.isEarned) { _, new in new && celebrates }
        .onAppear {
            if !playsCelebration { timeline.showFinal(placeCount: places.count) }
        }
        .task {
            isTitleFocused = true
            await makeShare()
        }
        .task(id: isSkipped) {
            if isSkipped {
                withAnimation(.smooth) { timeline.showFinal(placeCount: places.count) }
            } else if playsCelebration {
                await timeline.play(placeCount: places.count)
            }
        }
        .task(id: isLeaving) {
            guard isLeaving, await BadgeUnlockTimeline.pause(1200) else { return }
            dismiss()
            viewBadges?()
        }
    }

    private var playsCelebration: Bool {
        celebrates && !reduceMotion && !voiceOverEnabled
    }

    private var content: some View {
        VStack(spacing: 0) {
            if celebrates {
                NewBadgeRibbon(isShown: timeline.isSettled)
            }

            stage
                .padding(.top, .space200)
                .zIndex(-1)

            Spacer(minLength: 16)

            StickerTitle(title: progress.list.title, isShown: timeline.isSettled, pops: celebrates)
                .rotationEffect(.degrees(-3))
                .padding(.horizontal, .space600)
                .accessibilityFocused($isTitleFocused)

            if !celebrates {
                Text(
                    "Earned \(earnedAt, format: .dateTime.month(.abbreviated).year())",
                    comment: "Badges: under an earned badge; the value is the month it was earned"
                )
                .font(.matchaLabel)
                .foregroundStyle(.v2Text2)
                .padding(.top, .space200)
            }

            Spacer(minLength: 24)

            BadgeEarnedActions(share: share, viewBadges: leave)
                .padding(.horizontal, .space600)
                .offset(y: timeline.isSettled || reduceMotion ? 0 : 40)
                .opacity(timeline.isSettled ? 1 : 0)
                .animation(.easeOut(duration: 0.5).delay(0.5), value: timeline.isSettled)
        }
    }

    nonisolated private static let screenSpace = "BadgeEarnedScreen"
}

// MARK: - Stage

private extension BadgeEarnedView {
    var stage: some View {
        ZStack {
            BadgeRipple(color: .v2Matcha, scale: 1.5, trigger: timeline.greenRipple)
            BadgeRipple(color: .v2Primary, scale: 2.2, trigger: timeline.pinkRipple)
            BadgeRing(count: places.count, filled: timeline.filled, isClosed: timeline.isEarned)
                .frame(width: 222, height: 222)
                .keyframeAnimator(initialValue: 1.0, trigger: timeline.earnTrigger) { view, scale in
                    view.scaleEffect(scale)
                } keyframes: { _ in
                    KeyframeTrack {
                        CubicKeyframe(1.18, duration: 0.45)
                        CubicKeyframe(1.12, duration: 0.45)
                        LinearKeyframe(1.12, duration: 1)
                        SpringKeyframe(1, duration: 0.5, spring: .bouncy)
                    }
                }
            coin
            ForEach(places.indices, id: \.self) { index in
                if let url = places[index].photos.first {
                    BadgeOrbitPhoto(
                        url: url,
                        index: index,
                        count: places.count,
                        isHome: index < timeline.arrived,
                        isFlying: timeline.flying == index,
                        rippleTrigger: timeline.pinkRipple,
                        orbit: orbit,
                        drop: storyDrop
                    )
                }
            }
            if let story = timeline.story {
                PlaceStory(place: places[story])
                    .offset(y: storyDrop + 30)
                    .transition(.scale(scale: 0.9).combined(with: .opacity).combined(with: .offset(y: 30)))
                    .id(story)
            }
        }
        .frame(height: 380)
        .frame(maxWidth: .infinity)
        .background {
            BadgeRays()
                .frame(width: 720, height: 720)
                .rotationEffect(.degrees(timeline.raysTurn))
                .opacity(timeline.raysOpacity)
            RadialGradient(
                colors: [.v2Primary.opacity(0.22), .v2Primary.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: 161
            )
            .frame(width: 520, height: 520)
            .opacity(timeline.glowOpacity)
        }
        .overlay {
            if let confettiStart = timeline.confettiStart {
                BadgeConfetti(start: confettiStart)
                    .frame(width: 800, height: 1600)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityHidden(true)
    }

    var coin: some View {
        SpinningCoin(
            badge: progress.list.badge,
            engraving: progress.engraving,
            isEarned: timeline.isEarned,
            angle: timeline.angle,
            shine: timeline.shine
        )
        .frame(width: coinSize, height: coinSize)
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(Self.screenSpace))
        } action: { frame in
            coinFrame = frame
        }
        .earnPop(trigger: timeline.earnTrigger)
        .keyframeAnimator(initialValue: 1.0, trigger: timeline.pulse) { view, scale in
            view.scaleEffect(scale)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(1.05, duration: 0.11)
                CubicKeyframe(1, duration: 0.11)
            }
        }
        .scaleEffect(timeline.coinShown ? 1 : 0.6)
        .opacity(timeline.coinShown && !isLeaving ? 1 : 0)
        .gesture(spinGesture, isEnabled: timeline.isSettled && !isLeaving)
    }

    var spinGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let start = dragStart ?? timeline.angle
                dragStart = start
                timeline.angle = start + value.translation.width * 0.9
            }
            .onEnded { value in
                dragStart = nil
                let moved = abs(value.translation.width) > 4
                let target =
                    moved
                    ? ((timeline.angle + value.velocity.width * 0.45) / 180).rounded() * 180
                    : (timeline.angle / 180).rounded() * 180 + 180
                withAnimation(reduceMotion ? Animation.smooth(duration: 0.9) : .spring(duration: 0.9, bounce: 0.35)) {
                    timeline.angle = target
                }
                flips += 1
            }
    }

    var places: [ListPlace] { progress.list.places }

    var earnedAt: Date { progress.earnedAt ?? .now }

    func leave() {
        guard !isLeaving else { return }
        guard viewBadges != nil, !reduceMotion else {
            dismiss()
            viewBadges?()
            return
        }
        isLeaving = true
    }

    func makeShare() async {
        share = BadgeShare(progress: progress, scale: displayScale, photos: photoLoader)
        guard await BadgeShare.loadPhotos(of: progress, into: photoLoader) else { return }
        share = BadgeShare(progress: progress, scale: displayScale, photos: photoLoader)
    }
}

#if DEBUG
    #Preview("Light") {
        BadgeEarnedView(progress: ListProgress(list: SampleData.lists[0], visits: [:]), celebrates: true)
    }

    #Preview("Dark") {
        BadgeEarnedView(progress: ListProgress(list: SampleData.lists[7], visits: [:]), celebrates: true)
            .preferredColorScheme(.dark)
    }

    #Preview("Seen") {
        BadgeEarnedView(progress: ListProgress(list: SampleData.lists[0], visits: [:]), celebrates: false)
    }

    #Preview("AX3") {
        BadgeEarnedView(progress: ListProgress(list: SampleData.lists[5], visits: [:]), celebrates: true)
            .dynamicTypeSize(.accessibility3)
    }
#endif
