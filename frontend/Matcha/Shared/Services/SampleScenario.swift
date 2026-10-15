//
//  SampleScenario.swift
//  Matcha
//

import Foundation

/// The sample state the app shows, chosen in Debug with the launch argument
/// `-sampleScenario <case>`. Release builds always use `.normal`.
enum SampleScenario: String, Sendable {
    case normal
    case launch
    case homeLoading
    case homeError
    case homeOffline
    case homeEmpty
    case savedLoading
    case savedEmpty
    case fullyBooked

    static let defaultsKey = "sampleScenario"

    static var current: SampleScenario {
        current(from: .standard)
    }

    static func current(from defaults: UserDefaults) -> SampleScenario {
        #if DEBUG
        defaults.string(forKey: defaultsKey).flatMap(SampleScenario.init(rawValue:)) ?? .normal
        #else
        .normal
        #endif
    }
}
