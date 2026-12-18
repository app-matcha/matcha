//
//  ListPhoto.swift
//  Matcha
//

import SwiftUI

/// A place's or a list's photo from the network, or a plain placeholder when there is none yet.
struct ListPhoto: View {
    let url: URL?
    /// Small spots like pins and rows leave the icon out.
    var showsIcon = true
    var size = PhotoSize.large

    var body: some View {
        if let url {
            RemotePhoto(url: url, size: size)
        } else {
            Color.v2Subtle
                .overlay {
                    if showsIcon {
                        Image(systemName: "fork.knife")
                            .font(.title)
                            .foregroundStyle(.v2Line)
                    }
                }
                .accessibilityHidden(true)
        }
    }
}
