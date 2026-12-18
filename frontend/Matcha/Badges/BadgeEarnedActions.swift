//
//  BadgeEarnedActions.swift
//  Matcha
//

import SwiftUI

/// Share and "View badges" under an earned badge.
struct BadgeEarnedActions: View {
    let share: BadgeShare?
    let viewBadges: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            if let share {
                ShareLink(
                    item: share.image,
                    message: Text(verbatim: share.message),
                    preview: SharePreview(share.title, image: share.image)
                ) {
                    Label {
                        Text("Share", comment: "Badge earned: button that opens the share sheet with the badge card")
                    } icon: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                .buttonStyle(.matchaPrimary)
            }
            Button(action: viewBadges) {
                Text("View badges", comment: "Badge earned: button that closes the screen and opens all badges")
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2Text2)
                    .frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.plain)
        }
    }
}
