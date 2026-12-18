//
//  BadgeTile.swift
//  Matcha
//

import SwiftUI

/// A badge in a grid: the coin, the list's name, and when it was earned or how far along it is.
struct BadgeTile: View {
    let progress: ListProgress
    var isNew = false

    @ScaledMetric(relativeTo: .body) private var coinSize = 88.0

    var body: some View {
        VStack(spacing: 6) {
            BadgeCoin(badge: progress.list.badge, isEarned: progress.isComplete)
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: coinSize)
                .overlay(alignment: .topTrailing) {
                    if isNew {
                        Text("New", comment: "Badges: tag on a badge earned in the last few days")
                            .font(.matchaKicker)
                            .textCase(.uppercase)
                            .foregroundStyle(.v2On)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.v2Primary, in: .capsule)
                            .offset(x: 8, y: -4)
                    }
                }
            Text(verbatim: progress.list.title)
                .font(.matchaLabelSmall)
                .foregroundStyle(.v2Text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Group {
                if let earnedAt = progress.earnedAt {
                    Text(
                        "Earned \(earnedAt, format: .dateTime.month(.abbreviated).year())",
                        comment: "Badges: under an earned badge; the value is the month it was earned"
                    )
                } else if progress.visitedCount == 0 {
                    Text("Not started", comment: "Badges: under a badge with no places visited yet")
                } else {
                    Text(
                        "\(progress.visitedCount) of \(progress.total) visited",
                        comment: "List badge progress: places visited out of the list's total"
                    )
                }
            }
            .font(.matchaCaption)
            .foregroundStyle(.v2Text2)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    let viewModel = BadgesViewModel()
    HStack(alignment: .top) {
        ForEach(viewModel.highlights) { BadgeTile(progress: $0, isNew: viewModel.isNew($0)) }
    }
    .padding()
    .background(.v2Bg)
}

#Preview("AX3") {
    let viewModel = BadgesViewModel()
    HStack(alignment: .top) {
        ForEach(viewModel.highlights) { BadgeTile(progress: $0) }
    }
    .padding()
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
