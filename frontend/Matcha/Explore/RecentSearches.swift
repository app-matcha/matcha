//
//  RecentSearches.swift
//  Matcha
//

import SwiftUI

/// The user's recent searches in Explore, each running again on a tap.
struct RecentSearches: View {
    let viewModel: ExploreViewModel

    /// Called with the recent search to run again.
    let onSearch: (String) -> Void

    var body: some View {
        if !viewModel.recentSearches.isEmpty {
            SectionHeader(
                title: LocalizedStringResource(
                    "Recent",
                    comment: "Explore search: title above the user's recent searches"
                )
            )
            .padding(.top, .space200)
            ForEach(viewModel.recentSearches, id: \.self) { text in
                Button {
                    onSearch(text)
                } label: {
                    SearchResultRow(
                        title: Text(verbatim: text),
                        subtitle: Text("Recent search", comment: "Explore search: label under a recent search")
                    ) {
                        Image(systemName: "clock.fill")
                            .foregroundStyle(.v2Text)
                            .accessibilityHidden(true)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}
