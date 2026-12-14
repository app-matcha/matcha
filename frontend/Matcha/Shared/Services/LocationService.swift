//
//  LocationService.swift
//  Matcha
//

import CoreLocation
import Foundation

final class LocationService {
    static let shared = LocationService()

    private var session: CLServiceSession?

    func requestPermission() {
        session = CLServiceSession(authorization: .whenInUse)
    }

    /// The Use my location choice from onboarding and Settings; on until the user turns it off.
    var isOnForUser: Bool {
        UserDefaults.standard.object(forKey: Constants.useLocationOnKey) as? Bool ?? true
    }

    var isDeniedBySystem: Bool {
        [.denied, .restricted].contains(CLLocationManager().authorizationStatus)
    }

    /// With `asking`, the user tapped for their location, which turns Use my location back on.
    func current(asking: Bool = false) async -> CLLocationCoordinate2D? {
        if asking {
            UserDefaults.standard.set(true, forKey: Constants.useLocationOnKey)
        } else if !isOnForUser {
            return nil
        }
        let manager = CLLocationManager()
        if asking, manager.authorizationStatus == .notDetermined {
            requestPermission()
        } else {
            guard [.authorizedWhenInUse, .authorizedAlways].contains(manager.authorizationStatus) else { return nil }
        }
        if let location = manager.location, location.timestamp.timeIntervalSinceNow > -300 {
            return location.coordinate
        }
        do {
            for try await update in CLLocationUpdate.liveUpdates() {
                if let location = update.location { return location.coordinate }
                if update.authorizationDenied || update.locationUnavailable { return nil }
            }
        } catch {
            return nil
        }
        return nil
    }
}
