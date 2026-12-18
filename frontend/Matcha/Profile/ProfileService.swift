//
//  ProfileService.swift
//  Matcha
//

/// The user's profile and preferences. `LiveProfileService` asks the backend.
protocol ProfileService: AnyObject {
    /// The profile as last loaded; blank before the first load.
    func profile() -> UserProfile
    func refresh() async throws -> UserProfile
    func update(name: String, username: String) async throws -> UserProfile
    func syncName(_ name: String) async throws
    func syncCravings(_ cravings: [String]) async throws
    func syncUseLocation(_ useLocation: Bool) async throws
}
