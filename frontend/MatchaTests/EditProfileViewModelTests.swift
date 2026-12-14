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

    @Test func emptyNameDisablesSave() {
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        #expect(viewModel.canSave)
        viewModel.name = "   "
        #expect(!viewModel.canSave)
    }

    @Test func nameComesFromAndSavesToTheFirstName() async {
        defaults.set("Joana", forKey: Constants.firstNameKey)
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        #expect(viewModel.name == "Joana")
        viewModel.name = " Rita "
        let saved = await viewModel.save()
        #expect(saved)
        #expect(defaults.string(forKey: Constants.firstNameKey) == "Rita")
    }
}
