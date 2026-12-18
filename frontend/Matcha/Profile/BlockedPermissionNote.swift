//
//  BlockedPermissionNote.swift
//  Matcha
//

import SwiftUI

/// Explains under a Settings toggle that iOS has the permission off, with a link to change it there.
struct BlockedPermissionNote: View {
    let text: Text

    @Environment(\.openURL) private var openURL
    @ScaledMetric(relativeTo: .footnote) private var minHeight = 44.0

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            text
                .font(.matchaCaption)
                .foregroundStyle(.v2Text2)
            Button {
                // NOTE: the value of UIApplication.openSettingsURLString, which opens Matcha's page in iOS Settings.
                if let url = URL(string: "app-settings:") {
                    openURL(url)
                }
            } label: {
                Text("Open iOS Settings", comment: "Settings: link that opens Matcha's page in the iOS Settings app")
                    .font(.matchaLabelSmall)
                    .foregroundStyle(.v2SkyText)
                    .frame(minHeight: minHeight)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    BlockedPermissionNote(text: Text(verbatim: "Location is turned off for Matcha in iOS Settings."))
        .padding()
        .background(.v2Bg)
}
