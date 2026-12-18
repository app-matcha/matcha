//
//  LocationService.swift
//  Matcha
//

import CoreLocation
import Foundation
import OSLog

final class LocationService {
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: Constants.logSubsystem, category: "location")
    private var session: CLServiceSession?

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    /// The Use my location choice from onboarding and Settings; on until the user turns it off.
    var isOnForUser: Bool {
        defaults.object(forKey: Constants.useLocationOnKey) as? Bool ?? true
    }

    var isDeniedBySystem: Bool {
        [.denied, .restricted].contains(CLLocationManager().authorizationStatus)
    }

    /// How old a fix can be and still count as where the user is.
    private static let freshness: TimeInterval = 300

    func requestPermission() {
        session = CLServiceSession(authorization: .whenInUse)
    }

    /// With `asking`, the user tapped for their location, which turns Use my location back on.
    func current(asking: Bool = false) async -> CLLocationCoordinate2D? {
        if asking {
            defaults.set(true, forKey: Constants.useLocationOnKey)
        } else if !isOnForUser {
            return nil
        }
        let manager = CLLocationManager()
        if asking, manager.authorizationStatus == .notDetermined {
            requestPermission()
        } else {
            guard [.authorizedWhenInUse, .authorizedAlways].contains(manager.authorizationStatus) else { return nil }
        }
        if let location = manager.location, location.timestamp.timeIntervalSinceNow > -Self.freshness {
            return location.coordinate
        }
        return await liveCoordinate()
    }

    /// The first fix from live updates, or nil when the user denies access or no location is available.
    private func liveCoordinate() async -> CLLocationCoordinate2D? {
        do {
            for try await update in CLLocationUpdate.liveUpdates() {
                if let location = update.location { return location.coordinate }
                if update.authorizationDenied || update.locationUnavailable { return nil }
            }
        } catch {
            logger.warning("Location updates failed: \(error.localizedDescription)")
        }
        return nil
    }
}
