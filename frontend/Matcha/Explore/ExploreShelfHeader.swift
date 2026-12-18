//
//  ExploreShelfHeader.swift
//  Matcha
//

import SwiftUI

/// Tops the list of a shelf opened with See all: which shelf it is, and the way back to every list.
struct ExploreShelfHeader: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        HStack {
            Text(verbatim: title)
                .font(.matchaSection)
                .foregroundStyle(.v2Text)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(role: .close, action: onClose) {
                Label {
                    Text("Close", comment: "Explore: button that closes the shelf shown on the map")
                } icon: {
                    Image(systemName: "xmark")
                }
                .labelStyle(.iconOnly)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .tint(.v2Text)
        }
    }
}

#Preview("Light") {
    ExploreShelfHeader(title: "Hot right now") {}
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    ExploreShelfHeader(title: "Hot right now") {}
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
