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
        Group {
            switch viewModel.phase {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failed:
                ContentUnavailableView {
                    Label {
                        Text("Couldn’t load badges", comment: "Badges: title when the badges fail to load")
                    } icon: {
                        Image(systemName: "wifi.exclamationmark")
                    }
                } description: {
                    Text(
                        "Check your connection and try again.", comment: "Badges: message when the badges fail to load")
                } actions: {
                    Button {
                        Task { await viewModel.load() }
                    } label: {
                        Text("Try Again", comment: "Badges: button that loads the badges again")
                    }
                    .buttonStyle(.matchaPrimary)
                    .containerRelativeFrame(.horizontal) { width, _ in width - 2 * .screenMargin }
                }
            case .loaded:
                badges
            }
        }
        .background(.v2Bg)
        .navigationTitle(Text("Badges", comment: "Badges: screen title"))
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $shownBadge) { BadgeEarnedView(progress: $0, celebrates: celebrates) }
        .task { await viewModel.load() }
    }

    private var badges: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .space600) {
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
            .padding(.vertical, .space400)
        }
    }

    private var columns: Int {
        dynamicTypeSize.isAccessibilitySize ? 1 : 3
    }

    private func section<Tiles: View>(
        title: LocalizedStringResource,
        @ViewBuilder tiles: () -> Tiles
    ) -> some View {
        VStack(alignment: .leading, spacing: .space400) {
            SectionHeader(title: title)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), alignment: .top), count: columns),
                spacing: .space500,
                content: tiles
            )
        }
    }
}

#if DEBUG
    #Preview("Light") {
        NavigationStack {
            BadgesView(viewModel: BadgesViewModel(service: SampleListsService()))
        }
        .sampleEnvironment()
    }

    #Preview("Dark") {
        NavigationStack {
            BadgesView(viewModel: BadgesViewModel(service: SampleListsService()))
        }
        .sampleEnvironment()
        .preferredColorScheme(.dark)
    }

    #Preview("AX3") {
        NavigationStack {
            BadgesView(viewModel: BadgesViewModel(service: SampleListsService()))
        }
        .sampleEnvironment()
        .dynamicTypeSize(.accessibility3)
    }
#endif
