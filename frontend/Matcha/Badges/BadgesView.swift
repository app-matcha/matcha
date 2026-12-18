//
//  BadgesView.swift
//  Matcha
//

import SwiftUI

/// Every list badge: the ones earned, then the ones in progress or not started.
struct BadgesView: View {
    let viewModel: BadgesViewModel

    @State private var shownBadge: ListProgress?
    @State private var celebrates = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if !viewModel.earned.isEmpty {
                    section(
                        title: LocalizedStringResource("Earned", comment: "Badges: title above the earned badges")
                    ) {
                        ForEach(viewModel.earned) { progress in
                            Button {
                                celebrates = viewModel.opensCelebration(progress)
                                shownBadge = progress
                            } label: {
                                BadgeTile(progress: progress, isNew: viewModel.isNew(progress))
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(Text("Shows the badge", comment: "Badges: hint on an earned badge"))
                        }
                    }
                }
                if !viewModel.inProgress.isEmpty {
                    section(
                        title: LocalizedStringResource(
                            "In progress",
                            comment: "Badges: title above badges not earned yet"
                        )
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
        .fullScreenCover(item: $shownBadge) { BadgeEarnedView(progress: $0, celebrates: celebrates) }
        .task { await viewModel.load() }
    }

    private func section<Tiles: View>(
        title: LocalizedStringResource,
        @ViewBuilder tiles: () -> Tiles
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: title)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), alignment: .top), count: columns),
                spacing: 20,
                content: tiles
            )
        }
    }

    private var columns: Int {
        dynamicTypeSize.isAccessibilitySize ? 1 : 3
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
