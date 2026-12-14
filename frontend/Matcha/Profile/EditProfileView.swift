//
//  EditProfileView.swift
//  Matcha
//

import PhotosUI
import SwiftUI

struct EditProfileView: View {
    let onSaved: () -> Void

    @State private var viewModel = EditProfileViewModel()
    @State private var photo: Image?
    @State private var isSaving = false
    @State private var isPickingPhoto = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    Avatar(name: viewModel.name, photo: photo)
                    Button {
                        isPickingPhoto = true
                    } label: {
                        Text("Change photo", comment: "Edit profile: button that picks a new profile photo")
                            .font(.matchaLabel)
                            .foregroundStyle(.v2SkyText)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }

                LabeledTextField(title: LocalizedStringResource("Name", comment: "Edit profile: name field label")) {
                    TextField(text: $viewModel.name) {
                        Text("Name", comment: "Edit profile: name field label")
                    }
                    .textContentType(.name)
                }

                LabeledTextField(title: LocalizedStringResource(
                    "Username",
                    comment: "Edit profile: username field label"
                ), error: viewModel.usernameError) {
                    TextField(text: $viewModel.username) {
                        Text("Username", comment: "Edit profile: username field label")
                    }
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                }
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 24)
        }
        .background(.v2Bg)
        .safeAreaInset(edge: .bottom) {
            Button(action: save) {
                Text("Save changes", comment: "Edit profile: primary button that saves the profile")
            }
            .buttonStyle(.matchaPrimary)
            .disabled(!viewModel.canSave || isSaving)
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, 12)
            .background(.v2Bg)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Edit profile", comment: "Edit profile: screen title")
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
            }
        }
        .photosPicker(isPresented: $isPickingPhoto, selection: $viewModel.photoItem, matching: .images)
        .task(id: viewModel.photoItem) {
            photo = try? await viewModel.photoItem?.loadTransferable(type: Image.self)
        }
    }

    private func save() {
        isSaving = true
        Task {
            defer { isSaving = false }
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
