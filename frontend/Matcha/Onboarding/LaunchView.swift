//
//  LaunchView.swift
//  Matcha
//

import SwiftUI

struct LaunchView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let dotOpacities: [Double] = [1, 0.6, 0.3]

    var body: some View {
        VStack(spacing: 6) {
            Image(.mascotCozy)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 200)
                .accessibilityHidden(true)
            Text(verbatim: "Matcha")
                .font(.matchaDisplay)
                .foregroundStyle(.v2On)
            Text("Swipe. Eat. Repeat.")
                .font(.matchaBody)
                .foregroundStyle(.v2On.opacity(0.85))
        }
        .multilineTextAlignment(.center)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottom) {
            PhaseAnimator(reduceMotion ? [0] : [0, 1, 2]) { phase in
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { index in
                        Circle()
                            .fill(.v2On)
                            .frame(width: 10, height: 10)
                            .opacity(dotOpacity(index: index, phase: phase))
                    }
                }
            } animation: { _ in
                .easeInOut(duration: 0.3)
            }
            .padding(.bottom, 48)
            .accessibilityElement()
            .accessibilityLabel("Loading")
        }
        .background {
            LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
    }

    // NOTE: one-off stops from the Launch frame (cUGOs), not v2 tokens, so they stay the same in dark mode.
    private let gradient = [
        Color(red: 166 / 255, green: 216 / 255, blue: 115 / 255),
        Color(red: 116 / 255, green: 185 / 255, blue: 71 / 255)
    ]

    private func dotOpacity(index: Int, phase: Int) -> Double {
        dotOpacities[(index - phase + 3) % 3]
    }
}

#Preview {
    LaunchView()
}
