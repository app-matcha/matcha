//
//  ProfileView.swift
//  Matcha
//

import OSLog
import SwiftUI

struct ProfileView: View {
    let services: AppServices

    @State private var path: [ProfileRoute] = []
    @State private var profile: UserProfile
    @State private var showsSavedToast = false
    @State private var badges: BadgesViewModel
    @State private var shownBadge: ListProgress?
    @State private var celebratesBadge = false
    @AppStorage(Constants.firstNameKey) private var firstName = ""
    @Environment(AccountStore.self) private var account
    @Environment(\.selectedTab) private var selectedTab
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "profile")

    init(services: AppServices) {
        self.services = services
        _profile = State(initialValue: services.profiles.profile())
        _badges = State(initialValue: BadgesViewModel(service: services.lists))
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: .space600) {
                    ProfileIdentityRow(
                        name: displayName,
                        isGuest: account.isGuest,
                        memberSinceYear: profile.memberSinceYear
                    )

                    stats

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
                    NavigationLink(value: ProfileRoute.settings) {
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
                do {
                    profile = try await services.profiles.refresh()
                } catch {
                    // NOTE: the profile last loaded stays; the next visit to the tab asks again.
                    logger.warning("Couldn’t refresh the profile: \(error.localizedDescription)")
                }
            }
            .navigationDestination(for: ProfileRoute.self) { route in
                destination(for: route)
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

    private var stats: some View {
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
    }

    @ViewBuilder
    private func destination(for route: ProfileRoute) -> some View {
        switch route {
        case .settings:
            SettingsView(services: services, showsSavedToast: $showsSavedToast)
        case .editProfile:
            EditProfileView(profiles: services.profiles) {
                path.removeLast()
                showsSavedToast = true
            }
        case .continueWithEmail:
            ContinueWithEmailView(auth: services.auth) { path = [] }
        case .badges:
            BadgesView(viewModel: badges)
        }
    }
}

#if DEBUG
    #Preview("Light") {
        let services = AppServices.sample()
        ProfileView(services: services)
            .sampleEnvironment(services)
    }

    #Preview("Dark") {
        let services = AppServices.sample()
        ProfileView(services: services)
            .sampleEnvironment(services)
            .preferredColorScheme(.dark)
    }

    #Preview("AX3") {
        let services = AppServices.sample()
        ProfileView(services: services)
            .sampleEnvironment(services)
            .dynamicTypeSize(.accessibility3)
    }
#endif
