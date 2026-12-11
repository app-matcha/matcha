//
//  LocationService.swift
//  Matcha
//

import CoreLocation

final class LocationService {
    static let shared = LocationService()

    private var session: CLServiceSession?

    func requestPermission() {
        session = CLServiceSession(authorization: .whenInUse)
    }

    func current() async -> CLLocationCoordinate2D? {
        let manager = CLLocationManager()
        if manager.authorizationStatus == .notDetermined { requestPermission() }
        guard ![.denied, .restricted].contains(manager.authorizationStatus) else { return nil }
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
