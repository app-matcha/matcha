//
//  ListPageView.swift
//  Matcha
//

import SwiftUI

/// A list read like an article: a short intro, each place with its photos and a few lines, then what's next.
struct ListPageView: View {
    let progress: ListProgress
    let keepReading: [PlaceList]

    /// Once the cover has scrolled away the bar gets its background and title, so text never runs under its buttons.
    @State private var isPastHeader = false
    @ScaledMetric(relativeTo: .largeTitle) private var headerHeight = 360.0

    private var list: PlaceList { progress.list }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ListHeader(progress: progress)

                VStack(alignment: .leading, spacing: .space200) {
                    Text(
                        "Picked by Matcha · \(list.places.count) places",
                        comment: "List page: kicker above the intro; the value is the number of places"
                    )
                    .font(.matchaKicker)
                    .textCase(.uppercase)
                    .tracking(1.4)
                    .foregroundStyle(.v2PrimaryText)
                    Text(verbatim: list.lede)
                        .font(.matchaLede)
                        .foregroundStyle(.v2Text)
                }
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, .space600)

                ForEach(list.places.enumerated(), id: \.element.id) { index, place in
                    ListPlaceSection(
                        place: place,
                        rank: list.kind == .ranked ? index + 1 : nil,
                        isVisited: progress.isVisited(place)
                    )
                }

                ListEnding(progress: progress)
                    .padding(.horizontal, .screenMargin)

                if !keepReading.isEmpty {
                    Text("Keep reading", comment: "List page: title above other lists to read next")
                        .font(.matchaSection)
                        .foregroundStyle(.v2Text)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, .screenMargin)
                        .padding(.top, .space800)
                        .padding(.bottom, .space300)
                    ListShelf(lists: keepReading)
                }
            }
            .padding(.bottom, .space800)
        }
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top > headerHeight - 120
        } action: { _, past in
            isPastHeader = past
        }
        .ignoresSafeArea(edges: .top)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(.v2Bg)
        .navigationTitle(isPastHeader ? Text(verbatim: list.title) : Text(verbatim: ""))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackgroundVisibility(isPastHeader ? .automatic : .hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: shareMessage) {
                    Label {
                        Text("Share list", comment: "List page: button that shares the list")
                    } icon: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private var shareMessage: String {
        String(
            localized: "\(list.title), a list on Matcha 🍵",
            comment: "List page: message shared with a list; the value is its title"
        )
    }
}

#if DEBUG
    #Preview("Ranked") {
        NavigationStack {
            ListPageView(
                progress: ListProgress(list: SampleData.lists[0], visits: ["zhanglala": .now, "ryoshi": .now]),
                keepReading: Array(SampleData.lists.dropFirst().prefix(2))
            )
        }
        .sampleEnvironment()
    }

    #Preview("Tagged, dark") {
        NavigationStack {
            ListPageView(
                progress: ListProgress(list: SampleData.lists[2], visits: [:]),
                keepReading: Array(SampleData.lists.prefix(2))
            )
        }
        .sampleEnvironment()
        .preferredColorScheme(.dark)
    }

    #Preview("AX3") {
        NavigationStack {
            ListPageView(progress: ListProgress(list: SampleData.lists[0], visits: [:]), keepReading: [])
        }
        .sampleEnvironment()
        .dynamicTypeSize(.accessibility3)
    }
#endif
