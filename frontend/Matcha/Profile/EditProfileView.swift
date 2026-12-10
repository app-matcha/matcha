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

    private var homeAreaName: String {
        viewModel.areas.first { $0.id == viewModel.homeAreaID }?.name ?? ""
    }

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

                LabeledTextField(title: LocalizedStringResource(
                    "Home area",
                    comment: "Edit profile: home area picker label"
                )) {
                    Menu {
                        Picker(selection: $viewModel.homeAreaID) {
                            ForEach(viewModel.areas) { area in
                                Text(verbatim: area.name).tag(area.id)
                            }
                        } label: {
                            Text("Home area", comment: "Edit profile: home area picker label")
                        }
                    } label: {
                        HStack {
                            Text(verbatim: homeAreaName)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.matchaLabel)
                                .foregroundStyle(.v2Text2)
                                .accessibilityHidden(true)
                        }
                        .contentShape(.rect)
                    }
                    .accessibilityValue(Text(verbatim: homeAreaName))
                }
            }
            .padding(24)
        }
        .background(.v2Bg)
        .safeAreaInset(edge: .bottom) {
            Button(action: save) {
                Text("Save changes", comment: "Edit profile: primary button that saves the profile")
            }
            .buttonStyle(.matchaPrimary)
            .disabled(!viewModel.canSave || isSaving)
            .padding(.horizontal, 24)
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
