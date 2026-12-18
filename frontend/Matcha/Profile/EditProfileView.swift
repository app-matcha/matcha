//
//  EditProfileView.swift
//  Matcha
//

import SwiftUI

struct EditProfileView: View {
    let onSaved: () -> Void

    @State private var viewModel = EditProfileViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Avatar(name: viewModel.name)

                LabeledTextField(
                    title: LocalizedStringResource("Name", comment: "Edit profile: name field label"),
                    error: viewModel.nameError
                ) {
                    TextField(text: $viewModel.name) {
                        Text("Name", comment: "Edit profile: name field label")
                    }
                    .textContentType(.name)
                }

                VStack(alignment: .leading, spacing: 6) {
                    LabeledTextField(
                        title: LocalizedStringResource(
                            "Username",
                            comment: "Edit profile: username field label"
                        ), error: viewModel.usernameError
                    ) {
                        TextField(text: $viewModel.username) {
                            Text("Username", comment: "Edit profile: username field label")
                        }
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    }
                    if viewModel.usernameError == nil {
                        Text(EditProfileViewModel.usernameRules)
                            .font(.matchaCaption)
                            .foregroundStyle(.v2Text2)
                    }
                }
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 24)
        }
        .background(.v2Bg)
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: 12) {
                if let error = viewModel.saveError {
                    Label {
                        Text(error)
                    } icon: {
                        Image(systemName: "exclamationmark.circle.fill")
                    }
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Error)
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
            .background(.v2Bg)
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
