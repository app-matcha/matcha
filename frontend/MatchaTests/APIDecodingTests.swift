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
        let json = Data(
            """
            {"id":"7f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","is_guest":false,"name":"Rita","username":"rita.eats",
             "home_area_id":"alfama","member_since":"2026-12-10","stats":{"liked":3,"saved":2,"reviews":1,"leaves":0},
             "taste_shares":[{"category":"Ramen","percent":60},{"category":"Mexican","percent":40}]}
            """
            .utf8)
        let profile = try APIClient.decoder.decode(MeResponse.self, from: json).profile
        #expect(profile.name == "Rita")
        #expect(profile.username == "rita.eats")
        #expect(profile.memberSinceYear == 2026)
        #expect(profile.liked == 3)
        #expect(profile.saved == 2)
        #expect(
            profile.tasteShares == [
                TasteShare(label: "Ramen", percent: 60),
                TasteShare(label: "Mexican", percent: 40),
            ])
    }

    @Test func newGuestHasBlankProfile() throws {
        let json = Data(
            """
            {"id":"7f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","is_guest":true,"member_since":"2026-12-10",
             "stats":{},"taste_shares":[]}
            """
            .utf8)
        let profile = try APIClient.decoder.decode(MeResponse.self, from: json).profile
        #expect(profile.name.isEmpty)
        #expect(profile.liked == 0)
    }

    @Test func problemCarriesItsCode() throws {
        let json = Data(
            """
            {"type":"urn:matcha:problem:account_required","title":"Forbidden","status":403,"code":"account_required"}
            """
            .utf8)
        let problem = try APIClient.decoder.decode(APIProblem.self, from: json)
        #expect(problem.status == 403)
        #expect(problem.isAccountRequired)
    }

    @Test func restaurantDetailBecomesARestaurant() throws {
        let json = Data(
            """
            {"id":"0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b","slug":"forno-rossio","name":"Forno Rossio",
             "cuisine_line":"Pizza · Italian","price_level":2,"area":"Santa Maria Maior","closes_at":"24:00",
             "is_open_now":true,"hero_photo_url":"https://photos.matcha.test/a.jpg",
             "photo_urls":["https://photos.matcha.test/a.jpg","https://photos.matcha.test/b.jpg"],
             "address":"Praça Dom Pedro IV 1","phone":"+351213420607","price_range":"€15–20",
             "dishes":[{"name":"Lobster rice","photo_url":"https://photos.matcha.test/d.jpg"}],
             "hours":[{"weekday":1,"opens":"12:00","closes":"24:00"}],
             "menu_url":"https://forno.example/menu","menu_photo_urls":["https://photos.matcha.test/m.jpg"],
             "booking":{"provider":"TheFork","url":"https://www.thefork.pt/restaurante/forno-rossio-r1"}}
            """
            .utf8)
        let restaurant = try APIClient.decoder.decode(RestaurantResponse.self, from: json).restaurant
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

    @Test func deckCardWithoutDetail() throws {
        let json = Data(
            """
            {"deck_id":"5f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","algorithm_version":"nearest-1",
             "cards":[{"id":"0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b","name":"Tasca","distance_m":850,"photo_urls":[],
                       "tier":"nearby"}]}
            """
            .utf8)
        let deck = try APIClient.decoder.decode(DeckResponse.self, from: json)
        let restaurant = try #require(deck.cards.first?.restaurant)
        #expect(restaurant.distance?.converted(to: .meters).value == 850)
        #expect(restaurant.category == nil)
        #expect(restaurant.closesAt == nil)
        #expect(restaurant.address.isEmpty)
        #expect(restaurant.booking == nil)
    }

    @Test func cardDistanceIsRoundedMetresThenKilometres() throws {
        func cardDistance(_ meters: Int) throws -> Measurement<UnitLength>? {
            let json = Data(#"{"id":"r1","name":"Tasca","distance_m":\#(meters)}"#.utf8)
            return try APIClient.decoder.decode(RestaurantResponse.self, from: json).restaurant.cardDistance
        }
        #expect(try cardDistance(847) == Measurement(value: 850, unit: .meters))
        #expect(try cardDistance(996) == Measurement(value: 1, unit: .kilometers))
        #expect(try cardDistance(2437) == Measurement(value: 2.4, unit: .kilometers))
        let noDistance = Data(#"{"id":"r1","name":"Tasca"}"#.utf8)
        #expect(try APIClient.decoder.decode(RestaurantResponse.self, from: noDistance).restaurant.cardDistance == nil)
    }

    @Test func swipeIsSentInSnakeCaseWithAnISODate() throws {
        let swipe = SwipeRecord(
            id: UUID(),
            restaurantId: "0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b",
            deckId: nil,
            position: 3,
            action: SwipeAction.save.rawValue,
            clientTs: Date(timeIntervalSince1970: 1_797_000_000)
        )
        let json = try #require(String(data: APIClient.encoder.encode(swipe), encoding: .utf8))
        #expect(json.contains("\"restaurant_id\":\"0b9f6a7e-3c1d-4e2f-8a5b-6c7d8e9f0a1b\""))
        #expect(json.contains("\"client_ts\":\"2026-12-11T14:40:00Z\""))
        #expect(json.contains("\"action\":\"save\""))
        #expect(!json.contains("deck_id"))
    }

    @Test func matchReasonsBecomeLocalisedRows() throws {
        let json = Data(
            """
            {"id":"r1","name":"Forno","taste_fit":93,"match_reasons":[
              {"kind":"liked","values":{"count":4,"tag":"pizza"}},
              {"kind":"distance","values":{"meters":350}},
              {"kind":"friends","values":{}}
            ]}
            """
            .utf8)
        let restaurant = try APIClient.decoder.decode(RestaurantResponse.self, from: json).restaurant
        #expect(restaurant.tasteFit == 93)
        #expect(restaurant.matchReasons.map(\.kind) == [.liked, .distance])
        #expect(String(localized: restaurant.matchReasons[0].text) == "You liked 4 pizza spots")
    }
}
