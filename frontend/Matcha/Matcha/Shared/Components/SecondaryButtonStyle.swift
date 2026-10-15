//
//  SecondaryButtonStyle.swift
//  Matcha
//

import SwiftUI

/// For the choice beside a primary button.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration)
    }

    private struct Face: View {
        let configuration: ButtonStyleConfiguration

        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @ScaledMetric(relativeTo: .headline) private var minHeight = 56.0

        private let lip = 4.0

        var body: some View {
            configuration.label
                .font(.matchaButton)
                .foregroundStyle(.v2SkyText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: minHeight)
                .background(.v2Surface, in: .rect(cornerRadius: 16))
                .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(.v2Line, lineWidth: 2) }
                .contentShape(.rect(cornerRadius: 16))
                .offset(y: configuration.isPressed ? lip : 0)
                .background { RoundedRectangle(cornerRadius: 16).fill(.v2Line).offset(y: lip) }
                .padding(.bottom, lip)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.09), value: configuration.isPressed)
        }
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var matchaSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

#Preview("Light") {
    Button("I already have an account") {}
        .buttonStyle(.matchaSecondary)
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    Button("I already have an account") {}
        .buttonStyle(.matchaSecondary)
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    Button("I already have an account") {}
        .buttonStyle(.matchaSecondary)
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
