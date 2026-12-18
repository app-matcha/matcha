//
//  SampleListsService.swift
//  Matcha
//

#if DEBUG
    import CoreLocation
    import Foundation

    final class SampleListsService: ListsService {
        func lists() -> [PlaceList] {
            SampleData.lists
        }

        func visits(now: Date, calendar: Calendar) -> [Restaurant.ID: Date] {
            SampleData.visitDaysAgo.compactMapValues { calendar.date(byAdding: .day, value: -$0, to: now) }
        }

        func shelves(near _: CLLocationCoordinate2D?) -> Shelves {
            let places = SampleData.lists.flatMap(\.places)
            let pick = { (ids: [Restaurant.ID]) in ids.compactMap { id in places.first { $0.restaurantID == id } } }
            return Shelves(hot: pick(SampleData.hotRestaurantIDs), new: pick(SampleData.newRestaurantIDs))
        }

        func search(_ text: String, near _: CLLocationCoordinate2D?) -> [ListPlace] {
            var seen = Set<Restaurant.ID>()
            return SampleData.lists.flatMap(\.places)
                .filter { place in
                    (place.name.localizedStandardContains(text) || place.cuisine.localizedStandardContains(text))
                        && seen.insert(place.restaurantID).inserted
                }
        }

        func saved() -> [ListPlace] {
            []
        }
    }
#endif
