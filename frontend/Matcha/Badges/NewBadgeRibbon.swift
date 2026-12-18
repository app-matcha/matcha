//
//  NewBadgeRibbon.swift
//  Matcha
//

import SwiftUI

/// The pink "New badge" banner above a newly earned coin, its tails folded behind the band.
struct NewBadgeRibbon: View {
    /// Pops in when this turns true.
    var isShown = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let fold = Color.v2PrimaryLip.mix(with: .black, by: 0.25)

    var body: some View {
        ribbon
            .keyframeAnimator(initialValue: 1.0, trigger: !reduceMotion && isShown) { view, scale in
                view.scaleEffect(scale)
            } keyframes: { _ in
                KeyframeTrack {
                    MoveKeyframe(0.6)
                    LinearKeyframe(0.6, duration: 0.12)
                    CubicKeyframe(1.08, duration: 0.23)
                    CubicKeyframe(1, duration: 0.15)
                }
            }
            .opacity(isShown ? 1 : 0)
            .animation(.easeOut(duration: 0.2).delay(0.12), value: isShown)
    }

    private var ribbon: some View {
        Text("New badge", comment: "Badge earned: banner above the coin")
            .font(.matchaLabel)
            .textCase(.uppercase)
            .tracking(2.4)
            .foregroundStyle(.v2On)
            .shadow(color: fold.opacity(0.4), radius: 0, y: 1)
            .padding(.horizontal, .space500)
            .frame(minHeight: 34)
            .background(.v2Primary, in: .rect(cornerRadius: .radius050))
            .padding(.horizontal, .space400)
            .padding(.bottom, .space150)
            .background(alignment: .bottom) {
                HStack {
                    RibbonShape(notch: 9, trailingNotch: false)
                        .fill(.v2PrimaryLip)
                        .frame(width: 28)
                    Spacer()
                    RibbonShape(notch: 9, leadingNotch: false)
                        .fill(.v2PrimaryLip)
                        .frame(width: 28)
                }
                .frame(height: 26)
            }
            .overlay(alignment: .bottom) {
                HStack {
                    Path { path in
                        path.addLines([.zero, CGPoint(x: 17, y: 0), CGPoint(x: 17, y: 7)])
                    }
                    .fill(fold)
                    .frame(width: 17, height: 7)
                    Spacer()
                    Path { path in
                        path.addLines([.zero, CGPoint(x: 17, y: 0), CGPoint(x: 0, y: 7)])
                    }
                    .fill(fold)
                    .frame(width: 17, height: 7)
                }
                .padding(.horizontal, .space300)
            }
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview("Light") {
    NewBadgeRibbon()
        .padding()
        .background(.v2Bg)
}

#Preview("AX3") {
    NewBadgeRibbon()
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
