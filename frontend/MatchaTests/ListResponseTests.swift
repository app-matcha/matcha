//
//  ListResponseTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct ListResponseTests {
    private func decode<T: Decodable>(_ json: String) throws -> T {
        try JSONCoding.decoder().decode(T.self, from: Data(json.utf8))
    }

    @Test func shelvesBecomePlacesWithPinsAndPhotos() throws {
        let shelves: ExploreShelvesResponse = try decode(
            """
            {"hot": [{"id": "a1", "name": "Lupita", "cuisine_line": "Pizza", "price_level": 2,
                      "hero_photo_url": "https://x.test/hero.jpg", "photo_urls": ["https://x.test/1.jpg"],
                      "match_reasons": [], "location": {"lat": 38.7, "lng": -9.14}}],
             "new": []}
            """)
        let place = try #require(shelves.hot.first?.listPlace)

        #expect(place.restaurantID == "a1")
        #expect(place.metaLine == "Pizza · €€")
        #expect(place.spokenMetaLine == "Pizza · Price level 2 of 4")
        #expect(place.latitude == 38.7)
        #expect(place.photos.map(\.absoluteString) == ["https://x.test/hero.jpg", "https://x.test/1.jpg"])
        #expect(shelves.new.isEmpty)
    }

    @Test func placeWithoutLocationHasNoPin() throws {
        let card: RestaurantCardResponse = try decode(Fixture.card("b2", name: "Sala Rosa"))

        #expect(card.listPlace.coordinate == nil)
        #expect(card.listPlace.cuisine.isEmpty)
    }

    @Test func listDetailMapsToAPlaceListInOrder() throws {
        let detail: ListDetailResponse = try decode(
            """
            {"slug": "top-5-asian", "title": "Top 5 Asian", "lede": "Five stops.", "kind": "ranked",
             "featured": true, "place_count": 2, "places": [], "keep_reading": [],
             "ends_at": "2026-12-31T23:59:59Z", "badge": "top-5-asian", "closing": "Visit all.",
             "items": [
               {"position": 2, "blurb": "Second", "layout": "pair",
                "photo_urls": ["https://x.test/p1.jpg", "https://x.test/p2.jpg"],
                "restaurant": {"id": "r2", "name": "Ryoshi", "photo_urls": [], "match_reasons": [],
                               "location": {"lat": 38.71, "lng": -9.15}}},
               {"position": 1, "blurb": "First", "order": "Order the noodles.", "layout": "lead", "photo_urls": [],
                "restaurant": {"id": "r1", "name": "Zhanglala", "hero_photo_url": "https://x.test/z.jpg",
                               "photo_urls": [], "match_reasons": []}}
             ]}
            """)
        let list = detail.list

        #expect(list.id == "top-5-asian")
        #expect(list.kind == .ranked)
        #expect(list.endsAt != nil)
        #expect(list.places.map(\.restaurantID) == ["r1", "r2"])
        #expect(list.places[0].layout == .lead)
        #expect(list.places[0].order == "Order the noodles.")
        #expect(list.places[0].photos.map(\.absoluteString) == ["https://x.test/z.jpg"])
        #expect(list.places[1].photos.count == 2)
    }

    @Test func summaryDecodesWithOnlyWhatExploreNeeds() throws {
        let summaries: [ListSummaryResponse] = try decode(
            """
            [{"slug": "a", "title": "A", "kind": "tagged", "featured": false, "place_count": 0, "places": []}]
            """)

        #expect(summaries.map(\.slug) == ["a"])
        #expect(summaries.first?.featured == false)
    }
}
