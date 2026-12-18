//
//  EditProfileViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor @Suite(.serialized)
struct EditProfileViewModelTests {
    private let service = ProfileService(delay: .zero, usesBackend: false)
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "EditProfileViewModelTests-\(UUID().uuidString)"))
    }

    @Test func emptyNameShowsErrorOnSave() async {
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        viewModel.name = "   "
        #expect(await !viewModel.save())
        #expect(viewModel.nameError != nil)
        #expect(viewModel.usernameError == nil)
    }

    @Test func invalidUsernameShowsErrorOnSave() async {
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        for invalid in ["@jo", "joana eats", "joana-eats"] {
            viewModel.username = invalid
            #expect(await !viewModel.save())
            #expect(viewModel.usernameError != nil)
        }
    }

    @Test func saveUpdatesProfile() async throws {
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        viewModel.username = "@joana.bakes"
        let saved = await viewModel.save()
        let updated = service.profile()
        // NOTE: the profile is shared session state, so restore the sample after reading it.
        _ = try await service.update(name: "Joana Martins", username: "@joana.eats")
        #expect(saved)
        #expect(updated.username == "@joana.bakes")
    }

    @Test func nameComesFromAndSavesToTheFirstName() async throws {
        defaults.set("Joana", forKey: Constants.firstNameKey)
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        #expect(viewModel.name == "Joana")
        viewModel.name = " Rita "
        let saved = await viewModel.save()
        _ = try await service.update(name: "Joana Martins", username: "@joana.eats")
        #expect(saved)
        #expect(defaults.string(forKey: Constants.firstNameKey) == "Rita")
    }
}
