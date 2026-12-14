//
//  SettingsView.swift
//  Matcha
//

import SwiftUI

struct SettingsView: View {
    @Binding var showsSavedToast: Bool

    @State private var viewModel = SettingsViewModel()
    @Environment(AccountStore.self) private var account
    @Environment(SavedStore.self) private var savedStore

    private let leaves = RewardsService().balance().leaves

    var body: some View {
        List {
            Group {
                Section {
                    NavigationLink(value: ProfileRoute.editProfile) {
                        SettingsRow(
                            title: LocalizedStringResource("Edit profile", comment: "Settings: account row"),
                            systemImage: "person.fill",
                            iconColor: .v2Sky,
                            tileColor: .v2SkyTint
                        )
                    }
                    // NOTE: Email, Dietary preferences, Privacy and Help have no designed screen yet.
                    SettingsRow(
                        title: LocalizedStringResource("Email", comment: "Settings: account row"),
                        systemImage: "envelope.fill",
                        iconColor: .v2Sky,
                        tileColor: .v2SkyTint,
                        showsChevron: true
                    )
                } header: {
                    kicker(Text("Account", comment: "Settings: section kicker"))
                }

                Section {
                    Toggle(isOn: Binding(
                        get: { viewModel.notificationsOn },
                        set: { isOn in Task { await viewModel.setNotifications(isOn) } }
                    )) {
                        SettingsRow(
                            title: LocalizedStringResource("Notifications", comment: "Settings: preferences toggle"),
                            systemImage: "bell.fill",
                            iconColor: .v2Primary,
                            tileColor: .v2PrimaryTint
                        )
                    }
                    if viewModel.isNotificationsBlocked {
                        BlockedPermissionNote(text: Text(
                            "Notifications are turned off for Matcha in iOS Settings.",
                            comment: "Settings: note under the Notifications toggle when iOS has notifications off"
                        ))
                    }
                    Toggle(isOn: Binding(
                        get: { viewModel.useLocationOn },
                        set: { isOn in Task { await viewModel.setUseLocation(isOn) } }
                    )) {
                        SettingsRow(
                            title: LocalizedStringResource("Use my location", comment: "Settings: preferences toggle"),
                            systemImage: "mappin",
                            iconColor: .v2Matcha,
                            tileColor: .v2MatchaTint
                        )
                    }
                    if viewModel.isLocationBlocked {
                        BlockedPermissionNote(text: Text(
                            "Location is turned off for Matcha in iOS Settings.",
                            comment: "Settings: note under the Use my location toggle when iOS has location off"
                        ))
                    }
                    SettingsRow(
                        title: LocalizedStringResource("Dietary preferences", comment: "Settings: preferences row"),
                        systemImage: "leaf.fill",
                        iconColor: .v2Matcha,
                        tileColor: .v2MatchaTint,
                        showsChevron: true
                    )
                } header: {
                    kicker(Text("Preferences", comment: "Settings: section kicker"))
                }
                .tint(.v2Matcha)

                Section {
                    SettingsRow(
                        title: LocalizedStringResource("Privacy", comment: "Settings: about row"),
                        systemImage: "checkmark.shield.fill",
                        iconColor: .v2Grape,
                        tileColor: .v2GrapeTint,
                        showsChevron: true
                    )
                    SettingsRow(
                        title: LocalizedStringResource("Help", comment: "Settings: about row"),
                        systemImage: "questionmark.circle.fill",
                        iconColor: .v2Grape,
                        tileColor: .v2GrapeTint,
                        showsChevron: true
                    )
                } header: {
                    kicker(Text("About", comment: "Settings: section kicker"))
                }

                Section {
                    if account.isGuest {
                        NavigationLink(value: ProfileRoute.continueWithEmail) {
                            SettingsRow(
                                title: LocalizedStringResource(
                                    "Create account",
                                    comment: "Settings: a guest's row that opens Continue with email"
                                ),
                                systemImage: "person.crop.circle.badge.plus",
                                iconColor: .v2Matcha,
                                tileColor: .v2MatchaTint
                            )
                        }
                    } else {
                        Button(action: signOut) {
                            SettingsRow(
                                title: LocalizedStringResource("Sign out", comment: "Settings: button that signs out"),
                                systemImage: "rectangle.portrait.and.arrow.right",
                                iconColor: .v2Text2,
                                tileColor: .v2Subtle
                            )
                        }
                    }
                    Button {
                        viewModel.isDeleteDialogPresented = true
                    } label: {
                        SettingsRow(
                            title: LocalizedStringResource(
                                "Delete account",
                                comment: "Settings: button that opens the delete account dialog"
                            ),
                            systemImage: "trash.fill",
                            iconColor: .v2Error,
                            tileColor: .v2ErrorTint,
                            titleColor: .v2Error
                        )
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
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel.isDeleteDialogPresented)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Settings", comment: "Settings: screen title")
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
            }
        }
        .overlay(alignment: .bottom) {
            if showsSavedToast {
                ToastView(message: LocalizedStringResource(
                    "Saved changes",
                    comment: "Settings: toast after saving the edited profile"
                ))
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, 24)
                .transition(.opacity)
            }
        }
        .overlay {
            if viewModel.isDeleteDialogPresented {
                DeleteAccountDialog(
                    leaves: leaves,
                    isDeleting: viewModel.isDeleting,
                    error: viewModel.deleteError,
                    onDelete: deleteAccount,
                    onKeep: { viewModel.isDeleteDialogPresented = false }
                )
            }
        }
        .animation(.default, value: viewModel.isDeleteDialogPresented)
        .animation(.default, value: showsSavedToast)
        .sensoryFeedback(.warning, trigger: viewModel.isDeleteDialogPresented) { _, isPresented in isPresented }
        .task(id: showsSavedToast) {
            guard showsSavedToast else { return }
            try? await Task.sleep(for: .seconds(2))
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
        Task {
            // NOTE: AccountStore forgets a signed-in person when the session ends, but not a guest.
            if await viewModel.deleteAccount() {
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
