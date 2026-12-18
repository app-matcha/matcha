//
//  SearchResultRow.swift
//  Matcha
//

import SwiftUI

/// One row in Explore search: a thumbnail or icon, a title and a line under it.
struct SearchResultRow<Leading: View>: View {
    let title: Text
    let subtitle: Text
    @ViewBuilder let leading: Leading

    @ScaledMetric(relativeTo: .body) private var thumbnail = 56.0

    var body: some View {
        HStack(spacing: .space300) {
            leading
                .frame(width: thumbnail, height: thumbnail)
                .background(.v2Subtle)
                .clipShape(.rect(cornerRadius: .radius300))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: .space050) {
                title
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                subtitle
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    VStack {
        SearchResultRow(title: Text(verbatim: "Ramen"), subtitle: Text(verbatim: "Recent search")) {
            Image(systemName: "clock")
        }
        SearchResultRow(title: Text(verbatim: "Zhanglala"), subtitle: Text(verbatim: "Noodles · Chinese")) {
            Image(.photoRamen).resizable().scaledToFill()
        }
    }
    .padding()
    .background(.v2Bg)
}
