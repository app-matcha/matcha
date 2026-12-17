//
//  BadgesView.swift
//  Matcha
//

import SwiftUI

/// Every list badge: the ones earned, then the ones in progress or not started.
struct BadgesView: View {
    let viewModel: BadgesViewModel

    @State private var shownBadge: ListProgress?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if !viewModel.earned.isEmpty {
                    section(
                        title: LocalizedStringResource("Earned", comment: "Badges: title above the earned badges"),
                        count: Text(
                            "\(viewModel.earned.count) of \(viewModel.progresses.count)",
                            comment: "Badges: badges earned out of all badges"
                        )
                    ) {
                        ForEach(viewModel.earned) { progress in
                            Button {
                                shownBadge = progress
                            } label: {
                                BadgeTile(progress: progress, isNew: viewModel.isNew(progress))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if !viewModel.inProgress.isEmpty {
                    section(
                        title: LocalizedStringResource(
                            "In progress",
                            comment: "Badges: title above badges not earned yet"
                        ),
                        count: Text(viewModel.inProgress.count, format: .number)
                    ) {
                        ForEach(viewModel.inProgress) { BadgeTile(progress: $0) }
                    }
                }
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 16)
        }
        .background(.v2Bg)
        .navigationTitle(Text("Badges", comment: "Badges: screen title"))
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $shownBadge) { BadgeEarnedView(progress: $0) }
    }

    private func section<Tiles: View>(
        title: LocalizedStringResource,
        count: Text,
        @ViewBuilder tiles: () -> Tiles
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: title, trailing: count)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), alignment: .top), count: columns),
                spacing: 20,
                content: tiles
            )
        }
    }

    private var columns: Int {
        dynamicTypeSize.isAccessibilitySize ? 2 : 3
    }
}

#Preview("Light") {
    NavigationStack {
        BadgesView(viewModel: BadgesViewModel())
    }
}

#Preview("Dark") {
    NavigationStack {
        BadgesView(viewModel: BadgesViewModel())
    }
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    NavigationStack {
        BadgesView(viewModel: BadgesViewModel())
    }
    .dynamicTypeSize(.accessibility3)
}
