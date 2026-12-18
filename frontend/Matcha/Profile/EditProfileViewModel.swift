//
//  EditProfileViewModel.swift
//  Matcha
//

import Foundation
import Observation

@MainActor @Observable
final class EditProfileViewModel {
    var name: String
    var username: String
    private(set) var isSaving = false
    private(set) var nameError: LocalizedStringResource?
    private(set) var usernameError: LocalizedStringResource?
    private(set) var saveError: LocalizedStringResource?

    private let service: any ProfileService
    private let defaults: UserDefaults

    init(service: any ProfileService, defaults: UserDefaults = .standard) {
        self.service = service
        self.defaults = defaults
        let profile = service.profile()
        // NOTE: the Profile header shows this key; it is empty when sign-in skipped the name step.
        let firstName = defaults.string(forKey: Constants.firstNameKey) ?? ""
        name = firstName.isEmpty ? profile.name : firstName
        username = profile.username
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var trimmedUsername: String { username.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Matches `ProfileRules` on the backend.
    static let maxNameLength = 50

    /// Validates first and shows every problem inline; returns true once the server has the changes.
    func save() async -> Bool {
        guard !isSaving else { return false }
        saveError = nil
        nameError = Self.nameProblem(trimmedName)
        usernameError = Self.usernameProblem(trimmedUsername)
        guard nameError == nil, usernameError == nil else { return false }
        isSaving = true
        defer { isSaving = false }
        do {
            _ = try await service.update(name: trimmedName, username: trimmedUsername)
            defaults.set(trimmedName, forKey: Constants.firstNameKey)
            return true
        } catch let problem as APIProblem where problem.code == .usernameTaken {
            usernameError = LocalizedStringResource(
                "That username is taken.",
                comment: "Edit profile: error under the username field when someone else has it"
            )
        } catch let problem as APIProblem
            where problem.code == .invalidRequest
            && problem.detail?.hasPrefix("username") == true
        {
            usernameError = Self.usernameRules
        } catch let problem as APIProblem
            where problem.code == .invalidRequest
            && problem.detail?.hasPrefix("name") == true
        {
            nameError = Self.nameRules
        } catch {
            saveError = LocalizedStringResource(
                "Couldn’t save your changes. Check your connection and try again.",
                comment: "Edit profile: error above the Save Changes button when saving fails"
            )
        }
        return false
    }

    private static func nameProblem(_ name: String) -> LocalizedStringResource? {
        (1...maxNameLength).contains(name.count) ? nil : nameRules
    }

    private static func usernameProblem(_ username: String) -> LocalizedStringResource? {
        let handle = username.trimmingPrefix("@")
        // NOTE: the backend lowercases it, so capitals pass here.
        return handle.wholeMatch(of: /[A-Za-z0-9_.]{3,30}/) == nil ? usernameRules : nil
    }

    private static let nameRules = LocalizedStringResource(
        "Add a name of up to \(maxNameLength) characters.",
        comment: "Edit profile: error under the name field when it is empty or too long"
    )

    static let usernameRules = LocalizedStringResource(
        "Use 3 to 30 letters, numbers, dots or underscores.",
        comment: "Edit profile: hint and error under the username field"
    )
}
