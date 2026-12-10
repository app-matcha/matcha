//
//  EditProfileViewModel.swift
//  Matcha
//

import Foundation
import PhotosUI
import SwiftUI

@MainActor @Observable
final class EditProfileViewModel {
    var name: String
    var username: String
    var homeAreaID: Area.ID
    /// Previewed locally only; there is no photo upload yet.
    var photoItem: PhotosPickerItem?
    let areas: [Area]
    private(set) var usernameError: LocalizedStringResource?

    private let service: ProfileService
    private let defaults: UserDefaults

    init(
        service: ProfileService = .init(),
        areas: [Area] = RestaurantService().areas(),
        defaults: UserDefaults = .standard
    ) {
        self.service = service
        self.areas = areas
        self.defaults = defaults
        let profile = service.profile()
        // NOTE: the Profile header shows this key; it is empty when sign-in skipped the name step.
        let firstName = defaults.string(forKey: Constants.firstNameKey) ?? ""
        name = firstName.isEmpty ? profile.name : firstName
        username = profile.username
        homeAreaID = profile.homeAreaID.isEmpty ? areas.first?.id ?? "" : profile.homeAreaID
    }

    var canSave: Bool {
        !trimmedName.isEmpty && !trimmedUsername.isEmpty
    }

    func save() async -> Bool {
        guard canSave else { return false }
        usernameError = nil
        do {
            _ = try await service.update(name: trimmedName, username: trimmedUsername, homeAreaID: homeAreaID)
            defaults.set(trimmedName, forKey: Constants.firstNameKey)
            return true
        } catch let problem as APIProblem where problem.code == "username_taken" {
            usernameError = LocalizedStringResource(
                "That username is taken.",
                comment: "Edit profile: error under the username field when someone else has it"
            )
            return false
        } catch {
            return false
        }
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var trimmedUsername: String { username.trimmingCharacters(in: .whitespacesAndNewlines) }
}
