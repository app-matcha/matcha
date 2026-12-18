//
//  ProfileBadgesSection.swift
//  Matcha
//

import SwiftUI

/// Three badges on Profile, earned first, with See all for the rest.
struct ProfileBadgesSection: View {
    let viewModel: BadgesViewModel
    let onSeeAll: () -> Void
    let onOpen: (ListProgress) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: .space400) {
            SectionHeader(
                title: LocalizedStringResource("Badges", comment: "Profile: title of the badges section"),
                trailing: Text("See all", comment: "Profile: button that opens every badge"),
                action: onSeeAll
            )
            tilesLayout {
                ForEach(viewModel.highlights) { progress in
                    if progress.isComplete {
                        Button {
                            onOpen(progress)
                        } label: {
                            BadgeTile(progress: progress, isNew: viewModel.isNew(progress))
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(Text("Shows the badge", comment: "Badges: hint on an earned badge"))
                    } else {
                        BadgeTile(progress: progress)
                    }
                }
            }
        }
    }

    private var tilesLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: .space500))
            : AnyLayout(HStackLayout(alignment: .top, spacing: .space300))
    }
}

#if DEBUG
    #Preview("Light") {
        @Previewable @State var viewModel = BadgesViewModel(service: SampleListsService())
        ProfileBadgesSection(viewModel: viewModel, onSeeAll: NoAction.run, onOpen: NoAction.run)
            .task { await viewModel.load() }
            .padding()
            .background(.v2Bg)
    }

    #Preview("AX3") {
        @Previewable @State var viewModel = BadgesViewModel(service: SampleListsService())
        ProfileBadgesSection(viewModel: viewModel, onSeeAll: NoAction.run, onOpen: NoAction.run)
            .task { await viewModel.load() }
            .padding()
            .background(.v2Bg)
            .dynamicTypeSize(.accessibility3)
    }
#endif
