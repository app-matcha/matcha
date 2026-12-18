//
//  SettingsRow.swift
//  Matcha
//

import SwiftUI

struct SettingsRow: View {
    let title: LocalizedStringResource
    let systemImage: String
    let iconColor: Color
    let tileColor: Color
    var titleColor: Color = .v2Text
    var detail: String?
    var showsChevron = false

    @ScaledMetric(relativeTo: .body) private var tileSize = 36.0
    @ScaledMetric(relativeTo: .body) private var minHeight = 58.0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: 16) {
            // NOTE: The tile is decorative; at accessibility sizes it gives its width to the label.
            if !dynamicTypeSize.isAccessibilitySize {
                Image(systemName: systemImage)
                    .font(.matchaLabel)
                    .foregroundStyle(iconColor)
                    .frame(width: tileSize, height: tileSize)
                    .background(tileColor, in: .rect(cornerRadius: 10))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.matchaBodyStrong)
                    .foregroundStyle(titleColor)
                if let detail {
                    Text(verbatim: detail)
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Disabled)
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: minHeight)
        .contentShape(.rect)
    }
}

#Preview("Light") {
    VStack {
        SettingsRow(
            title: "Edit Profile",
            systemImage: "person.fill",
            iconColor: .v2Sky,
            tileColor: .v2SkyTint,
            showsChevron: true
        )
        SettingsRow(
            title: "Delete Account",
            systemImage: "trash.fill",
            iconColor: .v2Error,
            tileColor: .v2ErrorTint,
            titleColor: .v2Error
        )
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        SettingsRow(
            title: "Edit Profile",
            systemImage: "person.fill",
            iconColor: .v2Sky,
            tileColor: .v2SkyTint,
            showsChevron: true
        )
        SettingsRow(
            title: "Delete Account",
            systemImage: "trash.fill",
            iconColor: .v2Error,
            tileColor: .v2ErrorTint,
            titleColor: .v2Error
        )
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
