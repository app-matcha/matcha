//
//  ChipButton.swift
//  Matcha
//

import SwiftUI

struct ChipButton: View {
    let title: LocalizedStringResource
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .subheadline) private var height = 40.0

    var body: some View {
        Button(action: action) {
            Text(title)
                .lineLimit(1)
        }
        .buttonStyle(
            ChipStyle(
                isSelected: isSelected,
                height: height,
                animation: reduceMotion ? nil : .easeOut(duration: 0.09)
            )
        )
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private struct ChipStyle: ButtonStyle {
        let isSelected: Bool
        let height: CGFloat
        let animation: Animation?

        private let lip = 4.0

        func makeBody(configuration: Configuration) -> some View {
            let line: Color = isSelected ? .v2SkyTintLine : .v2Line
            let face: Color = isSelected ? .v2SkyTint : .v2Surface
            let text: Color = isSelected ? .v2SkyText : .v2Text
            configuration.label
                .font(.matchaLabel)
                .foregroundStyle(text)
                .padding(.horizontal, 16)
                .frame(minHeight: height)
                .background(face, in: .capsule)
                .overlay { Capsule().strokeBorder(line, lineWidth: 2) }
                .contentShape(.capsule)
                .offset(y: configuration.isPressed ? lip : 0)
                .background { Capsule().fill(line).offset(y: lip) }
                .padding(.bottom, lip)
                .animation(animation, value: configuration.isPressed)
        }
    }
}

#Preview("Light") {
    HStack {
        ChipButton(title: "Italian", isSelected: true) {}
        ChipButton(title: "Ramen", isSelected: false) {}
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    HStack {
        ChipButton(title: "Italian", isSelected: true) {}
        ChipButton(title: "Ramen", isSelected: false) {}
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    HStack {
        ChipButton(title: "Italian", isSelected: true) {}
        ChipButton(title: "Ramen", isSelected: false) {}
    }
    .padding()
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
