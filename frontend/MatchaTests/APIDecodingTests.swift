//
//  APIDecodingTests.swift
//  MatchaTests
//

import Foundation
import Testing

@testable import Matcha

@MainActor
struct APIDecodingTests {
    @Test func meBecomesAProfile() throws {
        let json = """
            {"id":"7f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","is_guest":false,"name":"Rita","username":"rita.eats",
             "home_area_id":"alfama","member_since":"2026-12-10","stats":{"liked":3,"saved":2,"reviews":1,"leaves":0},
             "taste_shares":[{"category":"Ramen","percent":60},{"category":"Mexican","percent":40}]}
            """
        let profile = try decode(MeResponse.self, json).profile
        #expect(profile.name == "Rita")
        #expect(profile.username == "rita.eats")
        #expect(profile.memberSinceYear == 2026)
        #expect(profile.liked == 3)
        #expect(profile.saved == 2)
        #expect(
            profile.tasteShares == [
                TasteShare(label: "Ramen", percent: 60),
                TasteShare(label: "Mexican", percent: 40),
            ]
        )
    }

    @Test func newGuestHasBlankProfile() throws {
        let json = """
            {"id":"7f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","is_guest":true,"member_since":"2026-12-10",
             "stats":{},"taste_shares":[]}
            """
        let profile = try decode(MeResponse.self, json).profile
        #expect(profile.name.isEmpty)
        #expect(profile.liked == 0)
    }

    @Test func meWithoutTasteSharesIsRejected() {
        let json = #"{"id":"7f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","is_guest":true,"stats":{}}"#
        #expect(throws: DecodingError.self) { try decode(MeResponse.self, json) }
    }

    @Test func problemCarriesItsCode() throws {
        let json = """
            {"type":"urn:matcha:problem:account_required","title":"Forbidden","status":403,"code":"account_required"}
            """
        let problem = try decode(APIProblem.self, json)
        #expect(problem.status == 403)
        #expect(problem.code == .accountRequired)
        #expect(problem.isPermanent)
    }

    @Test func problemWithOnlyAStatusIsAboutBlank() throws {
        let problem = try decode(APIProblem.self, #"{"status":429}"#)
        #expect(problem.type == "about:blank")
        #expect(problem.title.isEmpty)
        #expect(problem.code == nil)
        #expect(!problem.isPermanent)
    }

    @Test func restaurantDetailBecomesARestaurant() throws {
        let json = """
            {"id":"0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b","slug":"forno-rossio","name":"Forno Rossio",
             "cuisine_line":"Pizza · Italian","price_level":2,"area":"Santa Maria Maior","closes_at":"24:00",
             "is_open_now":true,"hero_photo_url":"https://photos.matcha.test/a.jpg",
             "photo_urls":["https://photos.matcha.test/a.jpg","https://photos.matcha.test/b.jpg"],
             "match_reasons":[],"address":"Praça Dom Pedro IV 1","phone":"+351213420607","price_range":"€15–20",
             "dishes":[{"name":"Lobster rice","photo_url":"https://photos.matcha.test/d.jpg"}],
             "hours":[{"weekday":1,"opens":"12:00","closes":"24:00"}],
             "menu_url":"https://forno.example/menu","menu_photo_urls":["https://photos.matcha.test/m.jpg"],
             "booking":{"provider":"TheFork","url":"https://www.thefork.pt/restaurante/forno-rossio-r1"}}
            """
        let restaurant = try decode(RestaurantDetailResponse.self, json).restaurant
        #expect(restaurant.name == "Forno Rossio")
        #expect(restaurant.category == .pizza)
        #expect(String(localized: restaurant.cuisine) == "Pizza · Italian")
        #expect(restaurant.neighbourhood == "Santa Maria Maior")
        #expect(restaurant.closesAt == DateComponents(hour: 0, minute: 0))
        #expect(restaurant.tasteFit == nil)
        #expect(restaurant.distance == nil)
        #expect(restaurant.photoURLs.count == 2)
        #expect(restaurant.booking?.url.host() == "www.thefork.pt")
        #expect(restaurant.booking?.provider == "TheFork")
        #expect(restaurant.priceRange == "€15–20")
        #expect(restaurant.hours == [OpeningInterval(weekday: 1, opens: 720, closes: 1440)])
        #expect(restaurant.dishes.first?.photoURL?.lastPathComponent == "d.jpg")
        #expect(restaurant.menuPhotoURLs.count == 1)
        #expect(restaurant.menuURL != nil)
    }

    // NOTE: a server deployed before the contract required these lists leaves the empty ones out.
    @Test(arguments: ["hours", "dishes", "menu_photo_urls"])
    func detailWithoutAListReadsItAsEmpty(field: String) throws {
        let detail = try #require(
            JSONSerialization.jsonObject(with: Data(Fixture.detail("r1").utf8)) as? [String: Any]
        )
        let trimmed = try JSONSerialization.data(withJSONObject: detail.filter { entry in entry.key != field })
        let restaurant = try JSONCoding.decoder().decode(RestaurantDetailResponse.self, from: trimmed).restaurant
        let lists = [restaurant.hours.count, restaurant.dishes.count, restaurant.menuPhotoURLs.count]
        #expect(lists.contains(0))
    }

    @Test(arguments: ["photo_urls", "match_reasons"])
    func cardWithoutAListReadsItAsEmpty(field: String) throws {
        let card = try #require(JSONSerialization.jsonObject(with: Data(Fixture.card("r1").utf8)) as? [String: Any])
        let trimmed = try JSONSerialization.data(withJSONObject: card.filter { entry in entry.key != field })
        let response = try JSONCoding.decoder().decode(RestaurantCardResponse.self, from: trimmed)
        let lists = [response.photoUrls.count, response.matchReasons.count]
        #expect(lists.contains(0))
    }

    @Test func profileWithoutTasteSharesReadsThemAsEmpty() throws {
        let profile = try decode(MeResponse.self, #"{"name":"Rita"}"#).profile
        let shares = profile.tasteShares
        #expect(shares.isEmpty)
    }

    @Test func listOfTheWrongTypeIsRejected() {
        let json = Fixture.card("r1", extra: #","match_reasons":"none""#)
        #expect(throws: DecodingError.self) { try decode(RestaurantCardResponse.self, json) }
    }

    @Test func timeOutsideTheDayIsRejected() {
        let json = Fixture.card("r1", extra: #","closes_at":"25:00""#)
        #expect(throws: DecodingError.self) { try decode(RestaurantCardResponse.self, json) }
    }

    @Test func deckCardWithoutDetail() throws {
        let json = """
            {"deck_id":"5f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","algorithm_version":"nearest-1",
             "cards":[{"id":"0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b","name":"Tasca","distance_m":850,"photo_urls":[],
                       "match_reasons":[],"tier":"nearby"}]}
            """
        let deck = try decode(DeckResponse.self, json)
        let restaurant = try #require(deck.cards.first?.restaurant)
        #expect(restaurant.distance?.converted(to: .meters).value == 850)
        #expect(restaurant.category == nil)
        #expect(restaurant.closesAt == nil)
        #expect(restaurant.address.isEmpty)
        #expect(restaurant.booking == nil)
        #expect(restaurant.hours.isEmpty)
    }

    @Test func cardDistanceIsRoundedMetresThenKilometres() throws {
        func cardDistance(_ meters: Int) throws -> Measurement<UnitLength>? {
            let json = Fixture.card("r1", extra: #","distance_m":\#(meters)"#)
            return try decode(RestaurantCardResponse.self, json).restaurant.cardDistance
        }
        #expect(try cardDistance(847) == Measurement(value: 850, unit: .meters))
        #expect(try cardDistance(996) == Measurement(value: 1, unit: .kilometers))
        #expect(try cardDistance(2437) == Measurement(value: 2.4, unit: .kilometers))
        let noDistance = try decode(RestaurantCardResponse.self, Fixture.card("r1"))
        #expect(noDistance.restaurant.cardDistance == nil)
    }

    @Test func swipeIsSentInSnakeCaseWithAnISODate() throws {
        let swipe = SwipeRecord(
            id: UUID(),
            restaurantId: "0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b",
            deckId: nil,
            position: 3,
            action: .save,
            clientTs: Date(timeIntervalSince1970: 1_797_000_000)
        )
        let json = try #require(String(data: JSONCoding.encoder().encode(swipe), encoding: .utf8))
        #expect(json.contains("\"restaurant_id\":\"0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b\""))
        #expect(json.contains("\"client_ts\":\"2026-12-11T14:40:00Z\""))
        #expect(json.contains("\"action\":\"save\""))
        #expect(!json.contains("deck_id"))
    }

    @Test func matchReasonsBecomeLocalisedRows() throws {
        let reasons = """
            ,"taste_fit":93,"match_reasons":[
              {"kind":"liked","values":{"count":4,"tag":"pizza"}},
              {"kind":"distance","values":{"meters":350}},
              {"kind":"friends","values":{}}
            ]
            """
        let json = #"{"id":"r1","name":"Forno","photo_urls":[]\#(reasons)}"#
        let restaurant = try decode(RestaurantCardResponse.self, json).restaurant
        #expect(restaurant.tasteFit == 93)
        #expect(restaurant.matchReasons.map(\.kind) == [.liked, .distance])
        #expect(String(localized: restaurant.matchReasons[0].text) == "You liked 4 pizza spots")
    }

    @Test func unknownMatchReasonIsRejected() {
        let json = #"{"id":"r1","name":"Forno","photo_urls":[],"match_reasons":[{"kind":"weather"}]}"#
        #expect(throws: DecodingError.self) { try decode(RestaurantCardResponse.self, json) }
    }

    @Test(arguments: [
        ("2026-12-31T23:59:59Z", 1_798_761_599.0),
        ("2026-12-31T23:59:59.250Z", 1_798_761_599.25),
        ("2026-12-31", 1_798_675_200.0),
    ])
    func datesDecodeWithOrWithoutATime(text: String, seconds: TimeInterval) throws {
        let stamp = try decode(Stamp.self, #"{"value":"\#(text)"}"#)
        #expect(stamp.value.timeIntervalSince1970 == seconds)
    }

    @Test func dateInAnotherFormatIsRejected() {
        #expect(throws: DecodingError.self) { try decode(Stamp.self, #"{"value":"31/12/2026"}"#) }
    }

    private func decode<Value: Decodable>(_ type: Value.Type, _ json: String) throws -> Value {
        try JSONCoding.decoder().decode(type, from: Data(json.utf8))
    }
}

/// A body with nothing but a date, to test the date strategy on its own.
nonisolated private struct Stamp: Decodable {
    let value: Date
}
