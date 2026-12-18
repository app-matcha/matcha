//
//  SettingsView.swift
//  Matcha
//

import AuthenticationServices
import SwiftUI

struct SettingsView: View {
    @Binding var showsSavedToast: Bool

    @State private var viewModel: SettingsViewModel
    @Environment(AccountStore.self) private var account
    @Environment(SavedStore.self) private var savedStore
    @Environment(\.authorizationController) private var authorizationController
    @Environment(\.scenePhase) private var scenePhase

    init(services: AppServices, showsSavedToast: Binding<Bool>) {
        _showsSavedToast = showsSavedToast
        _viewModel = State(
            initialValue: SettingsViewModel(
                auth: services.auth,
                profiles: services.profiles,
                location: services.location
            )
        )
    }

    var body: some View {
        Form {
            accountSection
            preferencesSection
            aboutSection
            accountActionsSection
        }
        .navigationTitle(Text("Settings", comment: "Settings: screen title"))
        .navigationBarTitleDisplayMode(.inline)
        .toast(isPresented: $showsSavedToast) {
            ToastView(
                message: LocalizedStringResource(
                    "Saved changes",
                    comment: "Settings: toast after saving the edited profile"
                )
            )
        }
        .announcesError(viewModel.deleteError ?? viewModel.preferenceError)
        .onAppear { viewModel.refreshPermissions() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { viewModel.refreshPermissions() }
        }
    }

    private var accountSection: some View {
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
    }

    private var preferencesSection: some View {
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
            if let error = viewModel.preferenceError {
                FieldError(message: error)
            } else if viewModel.isLocationBlocked {
                Text(
                    "Location is turned off for Matcha in iOS Settings.",
                    comment: "Settings: note under the Use my location toggle when iOS has location off"
                )
            }
        }
    }

    private var aboutSection: some View {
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
    }

    private var accountActionsSection: some View {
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

    private func signOut() {
        Task { await viewModel.signOut() }
    }

    private func deleteAccount() {
        Task { await deleteAccountAndForget() }
    }

    /// AccountStore forgets a signed-in person when the session ends, but not a guest, so this forgets them too.
    private func deleteAccountAndForget() async {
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

#if DEBUG
    #Preview("Light") {
        let services = AppServices.sample()
        NavigationStack {
            SettingsView(services: services, showsSavedToast: .constant(false))
        }
        .sampleEnvironment(services)
    }

    #Preview("Dark") {
        let services = AppServices.sample()
        NavigationStack {
            SettingsView(services: services, showsSavedToast: .constant(true))
        }
        .sampleEnvironment(services)
        .preferredColorScheme(.dark)
    }

    #Preview("AX3") {
        let services = AppServices.sample()
        NavigationStack {
            SettingsView(services: services, showsSavedToast: .constant(false))
        }
        .sampleEnvironment(services)
        .dynamicTypeSize(.accessibility3)
    }
#endif
