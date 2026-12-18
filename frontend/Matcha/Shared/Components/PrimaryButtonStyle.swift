//
//  PrimaryButtonStyle.swift
//  Matcha
//

import SwiftUI

/// One per screen. A destructive-role button turns it error red.
struct PrimaryButtonStyle: ButtonStyle {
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
        private var isDestructive: Bool { configuration.role == .destructive }
        private var face: Color { isDestructive ? .v2ErrorFace : .v2Primary }
        private var lipColor: Color { isDestructive ? .v2ErrorLip : .v2PrimaryLip }

        var body: some View {
            configuration.label
                .font(.matchaButton)
                .foregroundStyle(isEnabled ? Color.v2On : Color.v2Disabled)
                .multilineTextAlignment(.center)
                .padding(.horizontal, .space400)
                .padding(.vertical, .space300)
                .frame(maxWidth: .infinity, minHeight: minHeight)
                .background(isEnabled ? face : .v2Line, in: .rect(cornerRadius: .radius400))
                .contentShape(.rect(cornerRadius: .radius400))
                .offset(y: isEnabled && configuration.isPressed ? lip : 0)
                .background {
                    if isEnabled {
                        RoundedRectangle(cornerRadius: .radius400).fill(lipColor).offset(y: lip)
                    }
                }
                .padding(.bottom, lip)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.09), value: configuration.isPressed)
        }
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var matchaPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

#Preview("Light") {
    VStack {
        Button("Book a table", action: NoAction.run)
        Button("Book a table", action: NoAction.run).disabled(true)
    }
    .buttonStyle(.matchaPrimary)
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        Button("Book a table", action: NoAction.run)
        Button("Book a table", action: NoAction.run).disabled(true)
    }
    .buttonStyle(.matchaPrimary)
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    VStack {
        Button("Book a table", action: NoAction.run)
        Button("Book a table", action: NoAction.run).disabled(true)
    }
    .buttonStyle(.matchaPrimary)
    .padding()
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
