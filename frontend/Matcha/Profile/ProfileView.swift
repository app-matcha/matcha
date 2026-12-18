//
//  ProfileView.swift
//  Matcha
//

import SwiftUI

struct ProfileView: View {
    @State private var path: [ProfileRoute] = []
    @State private var profile = ProfileService().profile()
    @State private var showsSavedToast = false
    @State private var badges = BadgesViewModel()
    @State private var shownBadge: ListProgress?
    @State private var celebratesBadge = false
    @AppStorage(Constants.firstNameKey) private var firstName = ""
    @Environment(AccountStore.self) private var account
    @Environment(\.selectedTab) private var selectedTab
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    ProfileIdentityRow(
                        name: displayName,
                        isGuest: account.isGuest,
                        memberSinceYear: profile.memberSinceYear
                    )

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: statColumns)) {
                        StatColumn(
                            value: profile.liked,
                            label: LocalizedStringResource(
                                "liked", comment: "Profile: stat label under the number of places liked"
                            ))
                        StatColumn(
                            value: profile.saved,
                            label: LocalizedStringResource(
                                "saved", comment: "Profile: stat label under the number of places saved"
                            ))
                        StatColumn(
                            value: profile.reviews,
                            label: LocalizedStringResource(
                                "reviews", comment: "Profile: stat label under the number of reviews written"
                            ))
                    }

                    if account.isGuest {
                        GuestAccountCard { path.append(.continueWithEmail) }
                    }

                    TasteSection(shares: profile.tasteShares)

                    if !badges.highlights.isEmpty {
                        ProfileBadgesSection(viewModel: badges) {
                            path.append(.badges)
                        } onOpen: { progress in
                            celebratesBadge = badges.opensCelebration(progress)
                            shownBadge = progress
                        }
                    }
                }
                .padding([.horizontal, .bottom], .screenMargin)
            }
            .background(.v2Bg)
            .navigationTitle(Text("Profile", comment: "Profile tab: screen title"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        path.append(.settings)
                    } label: {
                        Label {
                            Text("Settings", comment: "Profile: button that opens Settings")
                        } icon: {
                            Image(systemName: "gearshape")
                        }
                    }
                }
            }
            // NOTE: refreshed each time the tab opens, so likes and saves made on Home show up.
            .task(id: selectedTab.wrappedValue) {
                guard selectedTab.wrappedValue == .profile else { return }
                await badges.load()
                if let refreshed = try? await ProfileService().refresh() {
                    profile = refreshed
                }
            }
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
                case .badges:
                    BadgesView(viewModel: badges)
                }
            }
            .fullScreenCover(item: $shownBadge) { progress in
                BadgeEarnedView(progress: progress, celebrates: celebratesBadge) { path.append(.badges) }
            }
        }
    }

    // NOTE: the first name from onboarding wins until profiles come from the backend.
    private var displayName: String {
        firstName.isEmpty ? profile.name : firstName
    }

    private var statColumns: Int {
        dynamicTypeSize.isAccessibilitySize ? 1 : 3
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
