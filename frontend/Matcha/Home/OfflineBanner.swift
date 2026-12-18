//
//  OfflineBanner.swift
//  Matcha
//

import SwiftUI

struct OfflineBanner: View {
    var body: some View {
        Label {
            Text("You’re offline, showing saved places", comment: "Home: banner shown over the deck when offline")
                .foregroundStyle(.v2Text)
        } icon: {
            Image(systemName: "wifi.slash")
                .foregroundStyle(.v2ButterText)
        }
        .font(.matchaLabel)
        .padding(.horizontal, .space400)
        .padding(.vertical, .space300)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.v2ButterTint, in: .rect(cornerRadius: .radius400))
        .onAppear {
            AccessibilityNotification.Announcement(
                String(
                    localized: "You’re offline, showing saved places",
                    comment: "Home: banner shown over the deck when offline"
                )
            )
            .post()
        }
    }
}

#Preview("Light") {
    OfflineBanner()
        .padding()
        .background(.v2Text2)
}

#Preview("Dark") {
    OfflineBanner()
        .padding()
        .background(.v2Text2)
        .preferredColorScheme(.dark)
}
