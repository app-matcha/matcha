//
//  ListShelf.swift
//  Matcha
//

import SwiftUI

/// List cards in a row that scrolls sideways; each opens its list.
struct ListShelf: View {
    let lists: [PlaceList]

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 12) {
                ForEach(lists) { list in
                    NavigationLink(value: ListRoute(listID: list.id)) {
                        ListCard(list: list)
                    }
                    .buttonStyle(.plain)
                    .containerRelativeFrame(.horizontal, count: 3, span: 2, spacing: 12)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, .screenMargin, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
    }
}
