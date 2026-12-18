//
//  ListsService.swift
//  Matcha
//

import CoreLocation
import Foundation

/// Explore's shelves, lists and search. `LiveListsService` asks the backend.
protocol ListsService: AnyObject {
    /// Explore order: the featured list first.
    func lists() async throws -> [PlaceList]
    /// Each confirmed visit's day, by restaurant.
    func visits(now: Date, calendar: Calendar) -> [Restaurant.ID: Date]
    func shelves(near: CLLocationCoordinate2D?) async throws -> Shelves
    /// Places whose name or cuisine matches, nearest first.
    func search(_ text: String, near: CLLocationCoordinate2D?) async throws -> [ListPlace]
    /// The user's saved places, for the map.
    func saved() async throws -> [ListPlace]
}
