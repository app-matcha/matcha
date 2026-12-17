//
//  FeaturedListCard.swift
//  Matcha
//

import SwiftUI

/// The list of the month at the top of Explore's lists, with its badge progress.
struct FeaturedListCard: View {
    let progress: ListProgress

    var body: some View {
        Color.clear
            .aspectRatio(16 / 10, contentMode: .fit)
            .overlay {
                Image(progress.list.cover)
                    .resizable()
                    .scaledToFill()
            }
            .overlay(PhotoScrim())
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    BadgeProgressRing(
                        badge: progress.list.badge,
                        total: progress.total,
                        visited: progress.visitedCount
                    )
                    Text(verbatim: progress.list.title)
                        .font(.matchaTitle)
                        .lineLimit(2)
                    ListProgressLine(progress: progress)
                        .font(.matchaLabel)
                }
                .foregroundStyle(.white)
                .padding(18)
            }
            .clipShape(.rect(cornerRadius: 24))
            .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    FeaturedListCard(progress: ListProgress(list: SampleData.lists[0], visits: ["zhanglala": .now, "ryoshi": .now]))
        .padding()
        .background(.v2Bg)
}

#Preview("AX3") {
    FeaturedListCard(progress: ListProgress(list: SampleData.lists[0], visits: [:]))
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
