//
//  ExploreLists.swift
//  Matcha
//

import SwiftUI

/// The sheet's content when no search is shown: loading, a retry when that fails, then the shelves.
struct ExploreLists: View {
    let viewModel: ExploreViewModel
    let onSeeAll: (ShelfRoute) -> Void
    let onRetry: () async -> Void

    var body: some View {
        switch viewModel.phase {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity)
                .padding(.top, .space600)
        case .failed:
            VStack(spacing: .space300) {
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
            .padding(.top, .space400)
        case .loaded:
            ExploreShelves(viewModel: viewModel, onSeeAll: onSeeAll)
        }
    }
}

#if DEBUG
    #Preview("Light") {
        @Previewable @State var viewModel = ExploreViewModel(service: SampleListsService())
        NavigationStack {
            ScrollView {
                ExploreLists(viewModel: viewModel, onSeeAll: NoAction.run) {
                    await viewModel.load()
                }
            }
            .background(.v2Bg)
        }
        .sampleEnvironment()
        .task { await viewModel.load() }
    }

    #Preview("AX3") {
        @Previewable @State var viewModel = ExploreViewModel(service: SampleListsService())
        NavigationStack {
            ScrollView {
                ExploreLists(viewModel: viewModel, onSeeAll: NoAction.run) {
                    await viewModel.load()
                }
            }
            .background(.v2Bg)
        }
        .sampleEnvironment()
        .task { await viewModel.load() }
        .dynamicTypeSize(.accessibility3)
    }
#endif
