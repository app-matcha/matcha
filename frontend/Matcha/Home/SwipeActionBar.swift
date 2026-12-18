//
//  SwipeActionBar.swift
//  Matcha
//

import SwiftUI

struct SwipeActionBar: View {
    let canRewind: Bool
    let onRewind: () -> Void
    let onSwipe: (SwipeAction) -> Void

    var body: some View {
        HStack(spacing: .space400) {
            Button("Rewind", systemImage: "arrow.counterclockwise", action: onRewind)
                .buttonStyle(CircleStyle(diameter: 48, face: .v2Surface, lip: .v2Line, icon: .v2Butter))
                .disabled(!canRewind)
            Button("Skip", systemImage: "xmark") { onSwipe(.skip) }
                .buttonStyle(CircleStyle(diameter: 64, face: .v2Surface, lip: .v2Line, icon: .v2Text2))
            Button("Save", systemImage: "bookmark.fill") { onSwipe(.save) }
                .buttonStyle(CircleStyle(diameter: 64, face: .v2Surface, lip: .v2Line, icon: .v2Sky))
            Button("Like", systemImage: "heart.fill") { onSwipe(.like) }
                .buttonStyle(CircleStyle(diameter: 72, face: .v2Primary, lip: .v2PrimaryLip, icon: .v2On))
        }
        .labelStyle(.iconOnly)
        // NOTE: 12 pt to the card above and, with the 4 pt lip, 12 pt to the tab bar below.
        .padding(EdgeInsets(top: .space300, leading: .screenMargin, bottom: .space200, trailing: .screenMargin))
        // NOTE: the bar keeps its fixed sizes so it fits one row; large text uses the Large Content Viewer.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private struct CircleStyle: ButtonStyle {
        let diameter: CGFloat
        let face: Color
        let lip: Color
        let icon: Color

        func makeBody(configuration: Configuration) -> some View {
            CircleFace(configuration: configuration, style: self)
        }
    }

    // NOTE: a style reads isEnabled from where it is applied, so the environment is read in an inner view.
    private struct CircleFace: View {
        let configuration: ButtonStyleConfiguration
        let style: CircleStyle

        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        private let lipHeight = 4.0

        var body: some View {
            configuration.label
                .font(style.diameter > 48 ? .title : .title3)
                .bold()
                .foregroundStyle(isEnabled ? style.icon : Color.v2Disabled)
                .frame(width: style.diameter, height: style.diameter)
                .background(style.face, in: .circle)
                .contentShape(.circle)
                .offset(y: isEnabled && configuration.isPressed ? lipHeight : 0)
                .background {
                    if isEnabled {
                        Circle().fill(style.lip).offset(y: lipHeight)
                    }
                }
                .opacity(isEnabled ? 1 : 0.7)
                .padding(.bottom, lipHeight)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.09), value: configuration.isPressed)
                .accessibilityShowsLargeContentViewer()
        }
    }
}

#Preview("Light") {
    SwipeActionBar(canRewind: true, onRewind: NoAction.run, onSwipe: NoAction.run)
        .padding()
        .background(.v2Text2)
}

#Preview("Dark") {
    SwipeActionBar(canRewind: false, onRewind: NoAction.run, onSwipe: NoAction.run)
        .padding()
        .background(.v2Text2)
        .preferredColorScheme(.dark)
}
