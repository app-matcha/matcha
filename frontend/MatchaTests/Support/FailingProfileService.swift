//
//  FailingProfileService.swift
//  MatchaTests
//

@testable import Matcha

/// The sample profile, except that each write fails with `error` while it is set.
@MainActor
final class FailingProfileService: ProfileService {
    var error: (any Error)?
    private let sample = SampleProfileService(delay: .zero)

    func profile() -> UserProfile {
        sample.profile()
    }

    func refresh() throws -> UserProfile {
        try check()
        return sample.refresh()
    }

    func update(name: String, username: String) async throws -> UserProfile {
        try check()
        return try await sample.update(name: name, username: username)
    }

    func syncName(_ name: String) throws {
        try check()
        sample.syncName(name)
    }

    func syncCravings(_ cravings: [String]) throws {
        try check()
        sample.syncCravings(cravings)
    }

    func syncUseLocation(_ useLocation: Bool) throws {
        try check()
        sample.syncUseLocation(useLocation)
    }

    private func check() throws {
        if let error { throw error }
    }
}
