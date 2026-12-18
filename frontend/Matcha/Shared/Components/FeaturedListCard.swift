//
//  FeaturedListCard.swift
//  Matcha
//

import SwiftUI

/// The list of the month at the top of Explore's lists, with its badge progress.
struct FeaturedListCard: View {
    let progress: ListProgress

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // NOTE: the text sets the height once it's taller than the photo's 16:10, so large text never gets cut off.
        ZStack(alignment: .bottomLeading) {
            Color.clear
                .aspectRatio(16 / 10, contentMode: .fit)
            VStack(alignment: .leading, spacing: 6) {
                BadgeProgressRing(
                    badge: progress.list.badge,
                    total: progress.total,
                    visited: progress.visitedCount
                )
                .accessibilityHidden(true)
                Text(verbatim: progress.list.title)
                    .font(.matchaTitle)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                ListProgressLine(progress: progress)
                    .font(.matchaLabel)
            }
            .foregroundStyle(.white)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { PhotoScrim() }
        }
        .background { ListPhoto(url: progress.list.cover) }
        .clipShape(.rect(cornerRadius: 24))
        .contentShape(.rect(cornerRadius: 24))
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
