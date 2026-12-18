//
//  SampleScenario.swift
//  Matcha
//

#if DEBUG
    import Foundation

    /// The sample state a Debug build shows when launched with `-sampleScenario <case>`; previews and tests pick one
    /// with `AppServices.sample(_:)`.
    enum SampleScenario: String, Sendable {
        case normal
        case launch
        case homeLoading
        case homeError
        case homeOffline
        case homeEmpty
        /// The deck comes in two batches.
        case homeRefill
        case savedLoading
        case savedEmpty
        /// Loading the saved places fails once, then succeeds.
        case savedError

        static let defaultsKey = "sampleScenario"

        /// The scenario the launch arguments ask for, `.normal` for a name it doesn't know, or nil when they ask for
        /// none and the app talks to the backend.
        static func launchScenario(from defaults: UserDefaults) -> Self? {
            guard let name = defaults.string(forKey: defaultsKey) else { return nil }
            return Self(rawValue: name) ?? .normal
        }
    }
#endif
