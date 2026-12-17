//
//  ListPageView.swift
//  Matcha
//

import SwiftUI

/// A list read like an article: a short intro, each place with its photos and a few lines, then what's next.
struct ListPageView: View {
    let progress: ListProgress
    let keepReading: [PlaceList]

    private var list: PlaceList { progress.list }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ListHeader(progress: progress)

                VStack(alignment: .leading, spacing: 8) {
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
                .padding(.vertical, 28)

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
                        .padding(.top, 36)
                        .padding(.bottom, 12)
                    ListShelf(lists: keepReading)
                }
            }
            .padding(.bottom, 32)
        }
        .ignoresSafeArea(edges: .top)
        .background(.v2Bg)
        .navigationBarTitleDisplayMode(.inline)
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

#Preview("Ranked") {
    NavigationStack {
        ListPageView(
            progress: ListProgress(list: SampleData.lists[0], visits: ["zhanglala": .now, "ryoshi": .now]),
            keepReading: Array(SampleData.lists.dropFirst().prefix(2))
        )
    }
    .environment(SavedStore())
}

#Preview("Tagged, dark") {
    NavigationStack {
        ListPageView(
            progress: ListProgress(list: SampleData.lists[2], visits: [:]),
            keepReading: Array(SampleData.lists.prefix(2))
        )
    }
    .environment(SavedStore())
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    NavigationStack {
        ListPageView(progress: ListProgress(list: SampleData.lists[0], visits: [:]), keepReading: [])
    }
    .environment(SavedStore())
    .dynamicTypeSize(.accessibility3)
}
