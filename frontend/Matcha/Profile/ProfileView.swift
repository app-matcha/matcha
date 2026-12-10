//
//  ProfileView.swift
//  Matcha
//

import SwiftUI

struct ProfileView: View {
    @State private var path: [ProfileRoute] = []
    @State private var profile = ProfileService().profile()
    @State private var showsSavedToast = false
    @AppStorage(Constants.firstNameKey) private var firstName = ""
    @Environment(AccountStore.self) private var account
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var settingsSize = 44.0

    private let leaves = RewardsService().balance().leaves
    private let summary = RewardsService().summary()
    private let chipColors: [(face: Color, text: Color)] = [
        (.v2PrimaryTint, .v2PrimaryText),
        (.v2SkyTint, .v2SkyText),
        (.v2MatchaTint, .v2MatchaText)
    ]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerLayout {
                        Avatar(name: displayName)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: displayName)
                                .font(.matchaHeadline)
                                .foregroundStyle(.v2Text)
                                .accessibilityAddTraits(.isHeader)
                            if account.isGuest {
                                Text("Guest · on this phone only", comment: "Profile: subtitle under a guest's name")
                                    .font(.matchaBody)
                                    .foregroundStyle(.v2Text2)
                            } else {
                                Text(
                                    "Eating Lisbon since \(profile.memberSinceYear, format: .number.grouping(.never))",
                                    comment: "Profile: subtitle under the name; the value is the year the user joined"
                                )
                                .font(.matchaBody)
                                .foregroundStyle(.v2Text2)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Button {
                            path.append(.settings)
                        } label: {
                            Label {
                                Text("Settings", comment: "Profile: button that opens Settings")
                            } icon: {
                                Image(systemName: "gearshape")
                            }
                            .labelStyle(.iconOnly)
                            .font(.matchaSection)
                            .foregroundStyle(.v2Text2)
                            .frame(minWidth: settingsSize, minHeight: settingsSize)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: statColumns)) {
                        StatColumn(value: profile.liked, label: LocalizedStringResource(
                            "liked", comment: "Profile: stat label under the number of places liked"
                        ))
                        StatColumn(value: profile.saved, label: LocalizedStringResource(
                            "saved", comment: "Profile: stat label under the number of places saved"
                        ))
                        StatColumn(value: profile.reviews, label: LocalizedStringResource(
                            "reviews", comment: "Profile: stat label under the number of reviews written"
                        ))
                        StatColumn(
                            value: leaves,
                            label: LocalizedStringResource(
                                "leaves", comment: "Profile: stat label under the leaves balance"
                            ),
                            valueColor: .v2MatchaText
                        )
                    }

                    if account.isGuest {
                        GuestAccountCard { path.append(.continueWithEmail) }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader(title: LocalizedStringResource(
                            "Your taste",
                            comment: "Profile: section title above the taste chips"
                        ))
                        FlowLayout {
                            ForEach(profile.tasteShares.indices, id: \.self) { index in
                                let (category, percent) = profile.tasteShares[index]
                                let colors = chipColors[index % chipColors.count]
                                TasteChip(category: category, percent: percent, face: colors.face, text: colors.text)
                            }
                        }
                    }

                    LisbonPassportSection(stamps: summary.stamps, total: summary.stampTotal)
                }
                .padding(24)
            }
            .background(.v2Bg)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .task { profile = (try? await ProfileService().refresh()) ?? ProfileService().profile() }
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .settings:
                    SettingsView(showsSavedToast: $showsSavedToast)
                case .editProfile:
                    EditProfileView {
                        path.removeLast()
                        showsSavedToast = true
                    }
                case .continueWithEmail:
                    ContinueWithEmailView { path = [] }
                }
            }
        }
    }

    // NOTE: the first name from onboarding wins until profiles come from the backend.
    private var displayName: String {
        firstName.isEmpty ? profile.name : firstName
    }

    private var headerLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(spacing: 16))
    }

    private var statColumns: Int {
        dynamicTypeSize.isAccessibilitySize ? 2 : 4
    }
}

#Preview("Light") {
    ProfileView()
        .environment(AccountStore())
}

#Preview("Dark") {
    ProfileView()
        .environment(AccountStore())
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    ProfileView()
        .environment(AccountStore())
        .dynamicTypeSize(.accessibility3)
}
