//
//  EditProfileViewModelTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct EditProfileViewModelTests {
    private let service = FailingProfileService()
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

    @Test(arguments: ["@jo", "joana eats", "joana-eats"])
    func invalidUsernameShowsErrorOnSave(username: String) async {
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        viewModel.username = username

        #expect(await !viewModel.save())
        #expect(viewModel.usernameError != nil)
    }

    @Test func saveUpdatesProfileAndFirstName() async {
        defaults.set("Joana", forKey: Constants.firstNameKey)
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        #expect(viewModel.name == "Joana")
        viewModel.name = " Rita "
        viewModel.username = "@joana.bakes"

        #expect(await viewModel.save())
        #expect(service.profile().username == "@joana.bakes")
        #expect(defaults.string(forKey: Constants.firstNameKey) == "Rita")
    }

    @Test func takenUsernameIsShownUnderTheField() async {
        service.error = APIProblem(status: 409, code: .usernameTaken)
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        viewModel.name = "Rita"
        viewModel.username = "rita.eats"

        #expect(await !viewModel.save())
        #expect(viewModel.usernameError != nil)
        #expect(viewModel.saveError == nil)
    }

    @Test func lostConnectionIsShownAboveTheButton() async {
        service.error = URLError(.notConnectedToInternet)
        let viewModel = EditProfileViewModel(service: service, defaults: defaults)
        viewModel.name = "Rita"
        viewModel.username = "rita.eats"

        #expect(await !viewModel.save())
        #expect(viewModel.saveError != nil)
        #expect(defaults.string(forKey: Constants.firstNameKey) == nil)
    }
}
