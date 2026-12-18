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
        VStack(spacing: .space100) {
            if let share {
                ShareLink(
                    item: share.image,
                    message: Text(verbatim: share.message),
                    preview: SharePreview(share.title, image: share.image)
                )
                .buttonStyle(.matchaPrimary)
            }
            Button(action: viewBadges) {
                Text("View badges", comment: "Badge earned: button that closes the screen and opens all badges")
                    .font(.matchaBodyStrong)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(.rect)
            }
            .buttonStyle(.borderless)
            .tint(.v2Text2)
        }
    }
}
