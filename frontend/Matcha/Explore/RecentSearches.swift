//
//  RecentSearches.swift
//  Matcha
//

import SwiftUI

/// The user's recent searches in Explore, each running again on a tap.
struct RecentSearches: View {
    let viewModel: ExploreViewModel
    /// Called after a recent search runs again.
    let onSearch: () -> Void

    var body: some View {
        if !viewModel.recentSearches.isEmpty {
            SectionHeader(
                title: LocalizedStringResource(
                    "Recent",
                    comment: "Explore search: title above the user's recent searches"
                )
            )
            .padding(.top, 8)
            ForEach(viewModel.recentSearches, id: \.self) { text in
                Button {
                    Task {
                        viewModel.query = text
                        if await viewModel.search(for: text) { onSearch() }
                    }
                } label: {
                    SearchResultRow(
                        title: Text(verbatim: text),
                        subtitle: Text("Recent search", comment: "Explore search: label under a recent search")
                    ) {
                        Image(systemName: "clock.fill")
                            .foregroundStyle(.v2Text)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    LazyVStack(alignment: .leading, spacing: 16) {
        RecentSearches(viewModel: viewModel) {}
    }
    .padding()
    .background(.v2Bg)
    .task { viewModel.remember("Ramen") }
}

#Preview("Dark") {
    @Previewable @State var viewModel = ExploreViewModel()
    LazyVStack(alignment: .leading, spacing: 16) {
        RecentSearches(viewModel: viewModel) {}
    }
    .padding()
    .background(.v2Bg)
    .task { viewModel.remember("Ramen") }
    .preferredColorScheme(.dark)
}
