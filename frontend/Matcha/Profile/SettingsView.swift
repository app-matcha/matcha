//
//  SettingsView.swift
//  Matcha
//

import AuthenticationServices
import SwiftUI

struct SettingsView: View {
    @Binding var showsSavedToast: Bool

    @State private var viewModel = SettingsViewModel()
    @Environment(AccountStore.self) private var account
    @Environment(SavedStore.self) private var savedStore
    @Environment(\.authorizationController) private var authorizationController
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        List {
            Group {
                Section {
                    NavigationLink(value: ProfileRoute.editProfile) {
                        SettingsRow(
                            title: LocalizedStringResource("Edit Profile", comment: "Settings: account row"),
                            systemImage: "person.fill",
                            iconColor: .v2Sky,
                            tileColor: .v2SkyTint
                        )
                    }
                    if !account.isGuest, let email = account.email {
                        SettingsRow(
                            title: LocalizedStringResource("Email", comment: "Settings: account row"),
                            systemImage: "envelope.fill",
                            iconColor: .v2Sky,
                            tileColor: .v2SkyTint,
                            detail: email
                        )
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    kicker(Text("Account", comment: "Settings: section kicker"))
                }

                Section {
                    Toggle(
                        isOn: Binding(
                            get: { viewModel.useLocationOn },
                            set: { isOn in Task { await viewModel.setUseLocation(isOn) } }
                        )
                    ) {
                        SettingsRow(
                            title: LocalizedStringResource("Use my location", comment: "Settings: preferences toggle"),
                            systemImage: "mappin",
                            iconColor: .v2Matcha,
                            tileColor: .v2MatchaTint
                        )
                    }
                    if viewModel.isLocationBlocked {
                        BlockedPermissionNote(
                            text: Text(
                                "Location is turned off for Matcha in iOS Settings.",
                                comment: "Settings: note under the Use my location toggle when iOS has location off"
                            ))
                    }
                } header: {
                    kicker(Text("Preferences", comment: "Settings: section kicker"))
                }
                .tint(.v2Matcha)

                Section {
                    if let url = URL(string: Constants.privacyPolicyURL) {
                        Link(destination: url) {
                            SettingsRow(
                                title: LocalizedStringResource("Privacy", comment: "Settings: about row"),
                                systemImage: "checkmark.shield.fill",
                                iconColor: .v2Grape,
                                tileColor: .v2GrapeTint
                            )
                        }
                    }
                    if let url = URL(string: Constants.supportURL) {
                        Link(destination: url) {
                            SettingsRow(
                                title: LocalizedStringResource("Help", comment: "Settings: about row"),
                                systemImage: "questionmark.circle.fill",
                                iconColor: .v2Grape,
                                tileColor: .v2GrapeTint
                            )
                        }
                    }
                } header: {
                    kicker(Text("About", comment: "Settings: section kicker"))
                }

                Section {
                    if account.isGuest {
                        NavigationLink(value: ProfileRoute.continueWithEmail) {
                            SettingsRow(
                                title: LocalizedStringResource(
                                    "Create Account",
                                    comment: "Settings: a guest's row that opens Continue with email"
                                ),
                                systemImage: "person.crop.circle.badge.plus",
                                iconColor: .v2Matcha,
                                tileColor: .v2MatchaTint
                            )
                        }
                    } else {
                        Button {
                            viewModel.isSignOutConfirmationPresented = true
                        } label: {
                            SettingsRow(
                                title: LocalizedStringResource(
                                    "Sign Out",
                                    comment: "Settings: button that asks to confirm signing out"
                                ),
                                systemImage: "rectangle.portrait.and.arrow.right",
                                iconColor: .v2Text2,
                                tileColor: .v2Subtle
                            )
                        }
                        .confirmationDialog(
                            Text("Sign out of Matcha?", comment: "Sign out confirmation: title"),
                            isPresented: $viewModel.isSignOutConfirmationPresented,
                            titleVisibility: .visible
                        ) {
                            Button(role: .destructive, action: signOut) {
                                Text("Sign Out", comment: "Sign out confirmation: button that signs out")
                            }
                        } message: {
                            Text(
                                "Your saves stay with your account. Sign in again to see them on this phone.",
                                comment: "Sign out confirmation: what happens to the person's saves"
                            )
                        }
                    }
                    Button(role: .destructive) {
                        viewModel.isDeleteConfirmationPresented = true
                    } label: {
                        SettingsRow(
                            title: LocalizedStringResource(
                                "Delete Account",
                                comment: "Settings: button that asks to confirm deleting the account"
                            ),
                            systemImage: "trash.fill",
                            iconColor: .v2Error,
                            tileColor: .v2ErrorTint,
                            titleColor: .v2Error
                        )
                        .overlay(alignment: .trailing) {
                            if viewModel.isDeleting {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(viewModel.isDeleting)
                    .confirmationDialog(
                        Text("Delete your account?", comment: "Delete account confirmation: title"),
                        isPresented: $viewModel.isDeleteConfirmationPresented,
                        titleVisibility: .visible
                    ) {
                        Button(role: .destructive, action: deleteAccount) {
                            Text(
                                "Delete Account",
                                comment: "Delete account confirmation: button that deletes the account"
                            )
                        }
                    } message: {
                        Text(
                            "Your saves, likes and reviews will be gone for good.",
                            comment: "Delete account confirmation: what is lost"
                        )
                    }
                    if let error = viewModel.deleteError {
                        Label {
                            Text(error)
                        } icon: {
                            Image(systemName: "exclamationmark.circle.fill")
                        }
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Error)
                    }
                } header: {
                    Color.clear
                        .frame(height: 8)
                        .accessibilityHidden(true)
                }
            }
            .listRowSeparator(.hidden)
            .listRowInsets(.vertical, 0)
            .listRowBackground(Color.v2Bg)
        }
        .listStyle(.plain)
        .buttonStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(.v2Bg)
        .navigationTitle(Text("Settings", comment: "Settings: screen title"))
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottom) {
            if showsSavedToast {
                ToastView(
                    message: LocalizedStringResource(
                        "Saved changes",
                        comment: "Settings: toast after saving the edited profile"
                    )
                )
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, 24)
                .transition(.opacity)
            }
        }
        .animation(.default, value: showsSavedToast)
        .announcesError(viewModel.deleteError)
        .onAppear { viewModel.refreshPermissions() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { viewModel.refreshPermissions() }
        }
        .task(id: showsSavedToast) {
            guard showsSavedToast else { return }
            try? await Task.sleep(for: .seconds(4))
            showsSavedToast = false
        }
    }

    private func kicker(_ title: Text) -> some View {
        title
            .font(.matchaKicker)
            .textCase(.uppercase)
            .tracking(1.44)
            .foregroundStyle(.v2Text2)
    }

    private func signOut() {
        Task { await viewModel.signOut() }
    }

    private func deleteAccount() {
        // swiftlint:disable:next unhandled_throwing_task - the only try is in the closure deleteAccount handles
        Task {
            // NOTE: AccountStore forgets a signed-in person when the session ends, but not a guest.
            let deleted = await viewModel.deleteAccount {
                try await AppleSignInViewModel.authorizationCode(using: authorizationController)
            }
            if deleted {
                AccessibilityNotification.Announcement(
                    String(
                        localized: LocalizedStringResource(
                            "Your account was deleted.",
                            comment: "Settings: VoiceOver announcement after the account is deleted"
                        ))
                )
                .post()
                account.forgetPerson(savedStore: savedStore)
            }
        }
    }
}

#Preview("Light") {
    NavigationStack {
        SettingsView(showsSavedToast: .constant(false))
    }
    .environment(AccountStore())
    .environment(SavedStore())
}

#Preview("Dark") {
    NavigationStack {
        SettingsView(showsSavedToast: .constant(true))
    }
    .environment(AccountStore())
    .environment(SavedStore())
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    NavigationStack {
        SettingsView(showsSavedToast: .constant(false))
    }
    .environment(AccountStore())
    .environment(SavedStore())
    .dynamicTypeSize(.accessibility3)
}
