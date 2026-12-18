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
        Form {
            Section {
                NavigationLink(value: ProfileRoute.editProfile) {
                    Label {
                        Text("Edit Profile", comment: "Settings: account row")
                    } icon: {
                        Image(systemName: "person")
                    }
                }
                if !account.isGuest, let email = account.email {
                    LabeledContent {
                        Text(verbatim: email)
                    } label: {
                        Label {
                            Text("Email", comment: "Settings: account row")
                        } icon: {
                            Image(systemName: "envelope")
                        }
                    }
                }
            } header: {
                Text("Account", comment: "Settings: section kicker")
            }

            Section {
                Toggle(
                    isOn: Binding(
                        get: { viewModel.useLocationOn },
                        set: { isOn in Task { await viewModel.setUseLocation(isOn) } }
                    )
                ) {
                    Label {
                        Text("Use my location", comment: "Settings: preferences toggle")
                    } icon: {
                        Image(systemName: "location")
                    }
                }
                .tint(.v2Matcha)
                // NOTE: the value of UIApplication.openSettingsURLString, which opens Matcha's page in iOS Settings.
                if viewModel.isLocationBlocked, let url = URL(string: "app-settings:") {
                    Link(destination: url) {
                        Text(
                            "Open iOS Settings",
                            comment: "Settings: link that opens Matcha's page in the iOS Settings app"
                        )
                    }
                }
            } header: {
                Text("Preferences", comment: "Settings: section kicker")
            } footer: {
                if viewModel.isLocationBlocked {
                    Text(
                        "Location is turned off for Matcha in iOS Settings.",
                        comment: "Settings: note under the Use my location toggle when iOS has location off"
                    )
                }
            }

            Section {
                if let url = URL(string: Constants.privacyPolicyURL) {
                    Link(destination: url) {
                        Label {
                            Text("Privacy", comment: "Settings: about row")
                        } icon: {
                            Image(systemName: "hand.raised")
                        }
                    }
                }
                if let url = URL(string: Constants.supportURL) {
                    Link(destination: url) {
                        Label {
                            Text("Help", comment: "Settings: about row")
                        } icon: {
                            Image(systemName: "questionmark.circle")
                        }
                    }
                }
            } header: {
                Text("About", comment: "Settings: section kicker")
            }

            Section {
                if account.isGuest {
                    NavigationLink(value: ProfileRoute.continueWithEmail) {
                        Label {
                            Text("Create Account", comment: "Settings: a guest's row that opens Continue with email")
                        } icon: {
                            Image(systemName: "person.crop.circle.badge.plus")
                        }
                    }
                } else {
                    SignOutRow(isConfirmationPresented: $viewModel.isSignOutConfirmationPresented, onSignOut: signOut)
                }
                DeleteAccountRow(
                    isConfirmationPresented: $viewModel.isDeleteConfirmationPresented,
                    isDeleting: viewModel.isDeleting,
                    onDelete: deleteAccount
                )
            } footer: {
                if let error = viewModel.deleteError {
                    FieldError(message: error)
                }
            }
        }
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
