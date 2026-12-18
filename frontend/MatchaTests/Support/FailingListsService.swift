//
//  FailingListsService.swift
//  MatchaTests
//

import CoreLocation
import Foundation

@testable import Matcha

/// The sample lists, except that each call fails with `error` while it is set.
@MainActor
final class FailingListsService: ListsService {
    var error: (any Error)?
    private let sample = SampleListsService()

    func lists() throws -> [PlaceList] {
        try check()
        return sample.lists()
    }

    func visits(now: Date, calendar: Calendar) -> [Restaurant.ID: Date] {
        sample.visits(now: now, calendar: calendar)
    }

    func shelves(near: CLLocationCoordinate2D?) throws -> Shelves {
        try check()
        return sample.shelves(near: near)
    }

    func search(_ text: String, near: CLLocationCoordinate2D?) throws -> [ListPlace] {
        try check()
        return sample.search(text, near: near)
    }

    func saved() throws -> [ListPlace] {
        try check()
        return sample.saved()
    }

    private func check() throws {
        if let error { throw error }
    }
}
