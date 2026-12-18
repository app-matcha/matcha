//
//  BadgeEarnedView.swift
//  Matcha
//

import SwiftUI

/// The moment a list is finished: each place flies into the ring, the coin unlocks with confetti, then spins.
struct BadgeEarnedView: View {
    let progress: ListProgress
    var viewBadges: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var share: BadgeShare?
    @State private var coinShown = false
    @State private var isEarned = false
    @State private var filled = 0
    @State private var arrived = 0
    @State private var flying: Int?
    @State private var story: Int?
    @State private var pulse = 0
    @State private var earnTrigger = 0
    @State private var greenRipple = 0
    @State private var pinkRipple = 0
    @State private var confettiStart: Date?
    @State private var raysTurn = 0.0
    @State private var raysOpacity = 0.0
    @State private var glowOpacity = 0.0
    @State private var shine = -1.0
    @State private var isSettled = false
    @State private var angle = 0.0
    @State private var dragStart: Double?
    @State private var flips = 0
    @State private var isLeaving = false

    private let coinSize = 196.0
    private let orbit = 156.0
    private let storyDrop = 252.0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Label {
                        Text("Close", comment: "Badge earned: button that closes the screen")
                    } icon: {
                        Image(systemName: "xmark")
                    }
                    .labelStyle(.iconOnly)
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
                    .frame(width: 32, height: 32)
                    .background(.v2Subtle, in: .circle)
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding(.horizontal, .screenMargin)

            NewBadgeRibbon()
                .keyframeAnimator(initialValue: 1.0, trigger: isSettled) { view, scale in
                    view.scaleEffect(scale)
                } keyframes: { _ in
                    KeyframeTrack {
                        MoveKeyframe(0.6)
                        LinearKeyframe(0.6, duration: 0.12)
                        CubicKeyframe(1.08, duration: 0.23)
                        CubicKeyframe(1, duration: 0.15)
                    }
                }
                .opacity(isSettled ? 1 : 0)
                .animation(.easeOut(duration: 0.2).delay(0.12), value: isSettled)
                .padding(.top, 6)

            stage
                .padding(.top, 9)
                .zIndex(-1)

            Spacer(minLength: 16)

            StickerTitle(title: progress.list.title)
                .rotationEffect(.degrees(-3))
                .keyframeAnimator(initialValue: TitlePose(), trigger: isSettled) { view, pose in
                    view.scaleEffect(pose.scale).rotationEffect(.degrees(pose.rotation))
                } keyframes: { _ in
                    KeyframeTrack(\.scale) {
                        MoveKeyframe(1.9)
                        LinearKeyframe(1.9, duration: 0.26)
                        CubicKeyframe(0.94, duration: 0.25)
                        CubicKeyframe(1, duration: 0.21)
                    }
                    KeyframeTrack(\.rotation) {
                        MoveKeyframe(6)
                        LinearKeyframe(6, duration: 0.26)
                        CubicKeyframe(-1, duration: 0.25)
                        CubicKeyframe(0, duration: 0.21)
                    }
                }
                .opacity(isSettled ? 1 : 0)
                .animation(.easeOut(duration: 0.15).delay(0.26), value: isSettled)
                .padding(.horizontal, 26)

            Spacer(minLength: 24)

            VStack(spacing: 4) {
                if let share {
                    ShareLink(
                        item: share.image,
                        message: Text(verbatim: share.message),
                        preview: SharePreview(share.title, image: share.image)
                    ) {
                        Text("Share", comment: "Badge earned: button that opens the share sheet with the badge card")
                    }
                    .buttonStyle(.matchaPrimary)
                }
                Button {
                    leave()
                } label: {
                    Text("View badges", comment: "Badge earned: button that closes the screen and opens all badges")
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2Text2)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
            .offset(y: isSettled ? 0 : 40)
            .opacity(isSettled ? 1 : 0)
            .animation(.easeOut(duration: 0.5).delay(0.5), value: isSettled)
        }
        .opacity(isLeaving ? 0 : 1)
        .animation(.easeIn(duration: 0.25), value: isLeaving)
        .overlay(alignment: .top) {
            if isLeaving {
                BadgeFlight(badge: progress.list.badge, engraving: engraving, angle: angle)
                    .frame(width: coinSize, height: coinSize)
                    .padding(.top, 340 - coinSize / 2 - 12)
            }
        }
        .padding(.vertical, 12)
        .background(.v2Bg)
        .sensoryFeedback(.impact(weight: .light), trigger: filled)
        .sensoryFeedback(.impact(weight: .light), trigger: flips)
        .sensoryFeedback(.success, trigger: isEarned)
        .task {
            share = BadgeShare(progress: progress, scale: displayScale)
            await play()
        }
    }

    private struct TitlePose {
        var scale = 1.0
        var rotation = 0.0
    }
}

// MARK: - Stage

private extension BadgeEarnedView {
    var stage: some View {
        ZStack {
            BadgeRipple(color: .v2Matcha, scale: 1.5, trigger: greenRipple)
            BadgeRipple(color: .v2Primary, scale: 2.2, trigger: pinkRipple)
            BadgeRing(count: places.count, filled: filled, isClosed: isEarned)
                .frame(width: 222, height: 222)
                .keyframeAnimator(initialValue: 1.0, trigger: earnTrigger) { view, scale in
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
                    photo(url, index: index)
                }
            }
            if let story {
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
                .rotationEffect(.degrees(raysTurn))
                .opacity(raysOpacity)
            RadialGradient(
                colors: [.v2Primary.opacity(0.22), .v2Primary.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: 161
            )
            .frame(width: 520, height: 520)
            .opacity(glowOpacity)
        }
        .overlay {
            if let confettiStart {
                BadgeConfetti(start: confettiStart)
                    .frame(width: 800, height: 1600)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(
            "Badge earned: \(progress.list.title)",
            comment: "Badge earned: spoken description of the badge; the value is the list's title"
        ))
    }

    var coin: some View {
        SpinningCoin(
            badge: progress.list.badge,
            engraving: engraving,
            isEarned: isEarned,
            angle: angle,
            shine: shine
        )
        .frame(width: coinSize, height: coinSize)
        .earnPop(trigger: earnTrigger)
        .keyframeAnimator(initialValue: 1.0, trigger: pulse) { view, scale in
            view.scaleEffect(scale)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(1.05, duration: 0.11)
                CubicKeyframe(1, duration: 0.11)
            }
        }
        .scaleEffect(coinShown ? 1 : 0.6)
        .opacity(coinShown && !isLeaving ? 1 : 0)
        .gesture(spinGesture, isEnabled: isSettled && !isLeaving)
    }

    func photo(_ url: URL, index: Int) -> some View {
        let isHome = index < arrived
        let radians = BadgeRing.angle(of: index, count: places.count) * .pi / 180
        let slot = CGSize(width: cos(radians) * orbit, height: sin(radians) * orbit)
        return PlacePhoto(url: url)
            .frame(width: 62, height: 62)
            .keyframeAnimator(initialValue: 1.0, trigger: pinkRipple) { view, scale in
                view.scaleEffect(scale)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(1, duration: Double(index) * 0.04)
                    CubicKeyframe(1.25, duration: 0.2)
                    CubicKeyframe(1, duration: 0.2)
                }
            }
            .scaleEffect(isHome ? 1 : 1.35)
            .offset(isHome ? slot : CGSize(width: 0, height: storyDrop))
            .opacity(isHome || flying == index ? 1 : 0)
    }

    var spinGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let start = dragStart ?? angle
                dragStart = start
                angle = start + value.translation.width * 0.9
            }
            .onEnded { value in
                dragStart = nil
                let moved = abs(value.translation.width) > 4
                let target = moved
                    ? ((angle + value.velocity.width * 0.45) / 180).rounded() * 180
                    : (angle / 180).rounded() * 180 + 180
                withAnimation(.spring(duration: 0.9, bounce: 0.35)) { angle = target }
                flips += 1
            }
    }

    // MARK: - Timeline

    var places: [ListPlace] { progress.list.places }

    var engraving: String {
        let month = (progress.earnedAt ?? .now).formatted(.dateTime.month(.abbreviated).year())
        return String(
            localized: "Matcha · \(progress.list.title) · \(month) ·",
            comment: "Badge back: text engraved around the coin; the values are the list's title and the month earned"
        )
        .uppercased()
    }

    func play() async {
        guard !reduceMotion else { return showFinal() }
        withAnimation(.spring(duration: 0.45, bounce: 0.4)) { coinShown = true }
        guard await pause(400), await playPlaces() else { return }
        flying = nil
        await playUnlock()
    }

    /// Says whether the screen is still showing once every place has landed.
    func playPlaces() async -> Bool {
        for index in places.indices {
            withAnimation(.spring(duration: 0.28, bounce: 0.3)) { story = index }
            guard await pause(330) else { return false }
            flying = index
            withAnimation(.timingCurve(0.4, 0, 0.2, 1, duration: 0.42)) { arrived = index + 1 }
            withAnimation(.easeOut(duration: 0.2).delay(0.06)) { story = nil }
            guard await pause(360) else { return false }
            filled = index + 1
            pulse += 1
            guard await pause(120) else { return false }
        }
        return true
    }

    func showFinal() {
        coinShown = true
        isEarned = true
        filled = places.count
        arrived = places.count
        raysOpacity = 0.6
        glowOpacity = 1
        isSettled = true
    }
}

// MARK: - Unlock

private extension BadgeEarnedView {
    func playUnlock() async {
        greenRipple += 1
        guard await pause(300) else { return }
        isEarned = true
        earnTrigger += 1
        withAnimation(.easeOut(duration: 0.7)) { glowOpacity = 1 }
        withAnimation(.easeOut(duration: 1.5)) { raysOpacity = 1 }
        withAnimation(.linear(duration: 5.2)) { raysTurn = 160 }
        guard await pause(180) else { return }
        confettiStart = .now
        pinkRipple += 1
        withAnimation(.easeInOut(duration: 0.7).delay(0.25)) { shine = 1 }
        withAnimation(.easeOut(duration: 3.6).delay(1.5)) { raysOpacity = 0.6 }
        guard await pause(1000) else { return }
        isSettled = true
        guard await pause(1400) else { return }
        withAnimation(.timingCurve(0.45, 0, 0.25, 1, duration: 1.4)) { angle = 380 }
        guard await pause(1400) else { return }
        withAnimation(.spring(duration: 0.3)) { angle = 360 }
    }

    /// Waits, and says whether the screen is still showing.
    func pause(_ milliseconds: Int) async -> Bool {
        (try? await Task.sleep(for: .milliseconds(milliseconds))) != nil
    }

    func leave() {
        isLeaving = true
        Task {
            guard await pause(1200) else { return }
            dismiss()
            viewBadges()
        }
    }
}

#Preview("Light") {
    BadgeEarnedView(progress: ListProgress(list: SampleData.lists[0], visits: [:]))
}

#Preview("Dark") {
    BadgeEarnedView(progress: ListProgress(list: SampleData.lists[7], visits: [:]))
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    BadgeEarnedView(progress: ListProgress(list: SampleData.lists[5], visits: [:]))
        .dynamicTypeSize(.accessibility3)
}
