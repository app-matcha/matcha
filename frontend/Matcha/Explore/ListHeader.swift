//
//  ListHeader.swift
//  Matcha
//

import SwiftUI

/// The cover photo at the top of a list page, with the title on it.
struct ListHeader: View {
    let progress: ListProgress

    @ScaledMetric(relativeTo: .largeTitle) private var height = 360.0

    var body: some View {
        Color.clear
            .frame(height: height)
            .overlay {
                Image(progress.list.cover)
                    .resizable()
                    .scaledToFill()
            }
            .overlay(PhotoScrim())
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    if progress.list.kind == .ranked {
                        BadgeProgressRing(
                            badge: progress.list.badge,
                            total: progress.total,
                            visited: progress.visitedCount
                        )
                    }
                    Text(verbatim: progress.list.title)
                        .font(.matchaTitle)
                        .accessibilityAddTraits(.isHeader)
                    Group {
                        if progress.list.kind == .ranked {
                            ListProgressLine(progress: progress)
                        } else {
                            Text("\(progress.total) places", comment: "List card: how many places the list has")
                        }
                    }
                    .font(.matchaLabel)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, .screenMargin)
                .padding(.bottom, 20)
            }
            .clipped()
    }
}
