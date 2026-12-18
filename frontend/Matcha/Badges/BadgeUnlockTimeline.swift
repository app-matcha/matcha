//
//  BadgeUnlockTimeline.swift
//  Matcha
//

import SwiftUI

/// The state of the badge unlock animation and the timeline that plays it: the places fly into the ring one by one,
/// then the coin is earned with ripples, rays, confetti and a spin.
@MainActor @Observable
final class BadgeUnlockTimeline {
    var coinShown = false
    var isEarned = false
    var filled = 0
    var arrived = 0
    var flying: Int?
    var story: Int?
    var pulse = 0
    var earnTrigger = 0
    var greenRipple = 0
    var pinkRipple = 0
    var confettiStart: Date?
    var raysTurn = 0.0
    var raysOpacity = 0.0
    var glowOpacity = 0.0
    var shine = -1.0
    var isSettled = false
    var angle = 0.0

    func play(placeCount: Int) async {
        withAnimation(.spring(duration: 0.45, bounce: 0.4)) { coinShown = true }
        guard await Self.pause(400), await playPlaces(count: placeCount) else { return }
        flying = nil
        await playUnlock()
    }

    /// Says whether the screen is still showing once every place has landed.
    private func playPlaces(count: Int) async -> Bool {
        for index in 0..<count {
            withAnimation(.spring(duration: 0.28, bounce: 0.3)) { story = index }
            guard await Self.pause(330) else { return false }
            flying = index
            withAnimation(.timingCurve(0.4, 0, 0.2, 1, duration: 0.42)) { arrived = index + 1 }
            withAnimation(.easeOut(duration: 0.2).delay(0.06)) { story = nil }
            guard await Self.pause(360) else { return false }
            filled = index + 1
            pulse += 1
            guard await Self.pause(120) else { return false }
        }
        return true
    }

    /// Jumps to the end: the coin earned and every place home.
    func showFinal(placeCount: Int) {
        story = nil
        flying = nil
        confettiStart = nil
        coinShown = true
        isEarned = true
        filled = placeCount
        arrived = placeCount
        raysOpacity = 0.6
        glowOpacity = 1
        isSettled = true
    }

    private func playUnlock() async {
        greenRipple += 1
        guard await Self.pause(300) else { return }
        isEarned = true
        earnTrigger += 1
        withAnimation(.easeOut(duration: 0.7)) { glowOpacity = 1 }
        withAnimation(.easeOut(duration: 1.5)) { raysOpacity = 1 }
        withAnimation(.linear(duration: 5.2)) { raysTurn = 160 }
        guard await Self.pause(180) else { return }
        confettiStart = .now
        pinkRipple += 1
        withAnimation(.easeInOut(duration: 0.7).delay(0.25)) { shine = 1 }
        withAnimation(.easeOut(duration: 3.6).delay(1.5)) { raysOpacity = 0.6 }
        guard await Self.pause(1000) else { return }
        isSettled = true
        guard await Self.pause(1400) else { return }
        withAnimation(.timingCurve(0.45, 0, 0.25, 1, duration: 1.4)) { angle = 380 }
        guard await Self.pause(1400) else { return }
        withAnimation(.spring(duration: 0.3)) { angle = 360 }
        guard await Self.pause(200) else { return }
        confettiStart = nil
    }

    /// Waits, and says whether the screen is still showing: leaving it cancels the task that plays the timeline.
    static func pause(_ milliseconds: Int) async -> Bool {
        do {
            try await Task.sleep(for: .milliseconds(milliseconds))
            return true
        } catch {
            return false
        }
    }
}
