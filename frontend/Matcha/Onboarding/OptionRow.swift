//
//  OptionRow.swift
//  Matcha
//

import SwiftUI

struct OptionRow: View {
    let title: LocalizedStringResource
    let systemImage: String
    let tint: Color
    let isSelected: Bool
    let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var minHeight = 60.0
    @ScaledMetric(relativeTo: .title2) private var iconWidth = 32.0

    var body: some View {
        Button(action: action) {
            HStack(spacing: .space300) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(tint)
                    .frame(width: iconWidth)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.matchaBodyStrong)
                    .foregroundStyle(isSelected ? Color.v2SkyText : .v2Text)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, .space400)
            .padding(.vertical, .space200)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(isSelected ? Color.v2SkyTint : .v2Surface, in: .rect(cornerRadius: .radius400))
            .overlay {
                RoundedRectangle(cornerRadius: .radius400)
                    .strokeBorder(line, lineWidth: 2)
            }
        }
        .buttonStyle(LipStyle(lip: line))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: isSelected)
    }

    private var line: Color {
        isSelected ? .v2SkyTintLine : .v2Line
    }
}

private extension OptionRow {
    struct LipStyle: ButtonStyle {
        let lip: Color

        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .offset(y: configuration.isPressed ? 4 : 0)
                .background {
                    RoundedRectangle(cornerRadius: .radius400)
                        .fill(lip)
                        .offset(y: 4)
                }
                .padding(.bottom, .space100)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.09), value: configuration.isPressed)
        }
    }
}

#Preview {
    VStack {
        OptionRow(
            title: "Pizza & Italian", systemImage: "fork.knife", tint: .v2Primary, isSelected: true,
            action: NoAction.run)
        OptionRow(
            title: "Seafood by the river", systemImage: "fish.fill", tint: .v2Sky, isSelected: false,
            action: NoAction.run)
    }
    .padding()
}
