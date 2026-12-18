//
//  EditProfileView.swift
//  Matcha
//

import SwiftUI

struct EditProfileView: View {
    let onSaved: () -> Void

    @State private var viewModel = EditProfileViewModel()

    var body: some View {
        Form {
            Section {
                Avatar(name: viewModel.name)
                    .frame(maxWidth: .infinity)
            }
            .listRowBackground(Color.clear)

            Section {
                TextField(text: $viewModel.name) {
                    Text("Name", comment: "Edit profile: name field label")
                }
                .textContentType(.name)
            } header: {
                Text("Name", comment: "Edit profile: name field label")
            } footer: {
                if let error = viewModel.nameError {
                    FieldError(message: error)
                }
            }

            Section {
                TextField(text: $viewModel.username) {
                    Text("Username", comment: "Edit profile: username field label")
                }
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit(save)
            } header: {
                Text("Username", comment: "Edit profile: username field label")
            } footer: {
                if let error = viewModel.usernameError {
                    FieldError(message: error)
                } else {
                    Text(EditProfileViewModel.usernameRules)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaBar(edge: .bottom) {
            VStack(alignment: .leading, spacing: 12) {
                if let error = viewModel.saveError {
                    FieldError(message: error)
                        .font(.footnote)
                }
                Button(action: save) {
                    if viewModel.isSaving {
                        Text("Saving…", comment: "Edit profile: Save Changes button while the profile saves")
                    } else {
                        Text("Save Changes", comment: "Edit profile: primary button that saves the profile")
                    }
                }
                .buttonStyle(.matchaPrimary)
                .disabled(viewModel.isSaving)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, 12)
        }
        .navigationTitle(Text("Edit Profile", comment: "Edit profile: screen title"))
        .navigationBarTitleDisplayMode(.inline)
        .announcesError(viewModel.nameError ?? viewModel.usernameError ?? viewModel.saveError)
    }

    private func save() {
        Task {
            if await viewModel.save() {
                onSaved()
            }
        }
    }
}

#Preview("Light") {
    NavigationStack {
        EditProfileView {}
    }
}

#Preview("Dark") {
    NavigationStack {
        EditProfileView {}
    }
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    NavigationStack {
        EditProfileView {}
    }
    .dynamicTypeSize(.accessibility3)
}
