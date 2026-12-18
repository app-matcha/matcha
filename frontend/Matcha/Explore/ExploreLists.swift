//
//  ExploreLists.swift
//  Matcha
//

import SwiftUI

/// The sheet's content when no search is shown: loading, a retry when that fails, then the shelves.
struct ExploreLists: View {
    let viewModel: ExploreViewModel
    let onSeeAll: (ShelfRoute) -> Void
    var onRetry: () async -> Void = {}

    var body: some View {
        switch viewModel.phase {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
        case .failed:
            VStack(spacing: 12) {
                Text("Couldn’t load Explore", comment: "Explore: message when the places fail to load")
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2Text2)
                Button {
                    Task { await onRetry() }
                } label: {
                    Text("Try again", comment: "Explore: button that loads the places again")
                }
                .buttonStyle(.matchaPrimary)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.top, 16)
        case .loaded:
            ExploreShelves(viewModel: viewModel, onSeeAll: onSeeAll)
        }
    }
}

#Preview("Light") {
    @Previewable @State var viewModel = ExploreViewModel()
    NavigationStack {
        ScrollView {
            ExploreLists(viewModel: viewModel) { _ in }
        }
        .background(.v2Bg)
    }
    .task { await viewModel.load() }
}

#Preview("AX3") {
    @Previewable @State var viewModel = ExploreViewModel()
    NavigationStack {
        ScrollView {
            ExploreLists(viewModel: viewModel) { _ in }
        }
        .background(.v2Bg)
    }
    .task { await viewModel.load() }
    .dynamicTypeSize(.accessibility3)
}
