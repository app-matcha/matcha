//
//  LiveProfileService.swift
//  Matcha
//

final class LiveProfileService: ProfileService {
    private let api: APIClient
    private var loaded = UserProfile.blank

    init(api: APIClient) {
        self.api = api
    }

    func profile() -> UserProfile {
        loaded
    }

    func refresh() async throws -> UserProfile {
        try remember(await api.fetch(API.me()))
    }

    func update(name: String, username: String) async throws -> UserProfile {
        let changes = MeUpdate(name: name, username: String(username.trimmingPrefix("@")))
        return try remember(await api.fetch(API.updateMe(changes)))
    }

    func syncName(_ name: String) async throws {
        _ = try remember(await api.fetch(API.updateMe(MeUpdate(name: name))))
    }

    func syncCravings(_ cravings: [String]) async throws {
        try await updatePreferences { $0.cravings = cravings }
    }

    func syncUseLocation(_ useLocation: Bool) async throws {
        try await updatePreferences { $0.useLocation = useLocation }
    }

    /// The API replaces every preference at once, so this reads them, changes some and writes them all back.
    /// A failed read sends nothing, as writing would wipe the choices it couldn't read.
    private func updatePreferences(_ change: (inout Preferences) -> Void) async throws {
        var preferences = try await api.fetch(API.preferences())
        change(&preferences)
        try await api.send(API.replacePreferences(preferences))
    }

    private func remember(_ response: MeResponse) -> UserProfile {
        loaded = response.profile
        return loaded
    }
}
