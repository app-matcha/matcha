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

    // NOTE: a style reads isEnabled from where it is applied, so the environment is read in an inner view.
    private struct Face: View {
        let configuration: ButtonStyleConfiguration

        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @ScaledMetric(relativeTo: .headline) private var minHeight = 56.0

        private let lip = 4.0

        var body: some View {
            configuration.label
                .font(.matchaButton)
                .foregroundStyle(isEnabled ? Color.v2SkyText : Color.v2Disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal, .space400)
                .padding(.vertical, .space300)
                .frame(maxWidth: .infinity, minHeight: minHeight)
                .background(isEnabled ? Color.v2Surface : Color.v2Subtle, in: .rect(cornerRadius: .radius400))
                .overlay {
                    if isEnabled {
                        RoundedRectangle(cornerRadius: .radius400).strokeBorder(.v2Line, lineWidth: 2)
                    }
                }
                .contentShape(.rect(cornerRadius: .radius400))
                .offset(y: isEnabled && configuration.isPressed ? lip : 0)
                .background {
                    if isEnabled {
                        RoundedRectangle(cornerRadius: .radius400).fill(.v2Line).offset(y: lip)
                    }
                }
                .padding(.bottom, lip)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.09), value: configuration.isPressed)
        }
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var matchaSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

#Preview("Light") {
    VStack {
        Button("I already have an account", action: NoAction.run)
        Button("I already have an account", action: NoAction.run).disabled(true)
    }
    .buttonStyle(.matchaSecondary)
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        Button("I already have an account", action: NoAction.run)
        Button("I already have an account", action: NoAction.run).disabled(true)
    }
    .buttonStyle(.matchaSecondary)
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    Button("I already have an account", action: NoAction.run)
        .buttonStyle(.matchaSecondary)
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
