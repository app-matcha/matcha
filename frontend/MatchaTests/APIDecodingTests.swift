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
        let json = Data("""
        {"id":"7f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","is_guest":false,"name":"Rita","username":"rita.eats",
         "home_area_id":"alfama","member_since":"2026-12-10","stats":{"liked":3,"saved":2,"reviews":1,"leaves":0},
         "taste_shares":[{"category":"ramen","percent":60},{"category":"tacos","percent":40}]}
        """.utf8)
        let profile = try APIClient.decoder.decode(MeResponse.self, from: json).profile
        #expect(profile.name == "Rita")
        #expect(profile.username == "rita.eats")
        #expect(profile.homeAreaID == "alfama")
        #expect(profile.memberSinceYear == 2026)
        #expect(profile.liked == 3)
        #expect(profile.tasteShares.map(\.0) == [.ramen])
    }

    @Test func newGuestHasBlankProfile() throws {
        let json = Data("""
        {"id":"7f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","is_guest":true,"member_since":"2026-12-10",
         "stats":{},"taste_shares":[]}
        """.utf8)
        let profile = try APIClient.decoder.decode(MeResponse.self, from: json).profile
        #expect(profile.name.isEmpty)
        #expect(profile.homeAreaID.isEmpty)
        #expect(profile.liked == 0)
    }

    @Test func problemCarriesItsCode() throws {
        let json = Data("""
        {"type":"urn:matcha:problem:account_required","title":"Forbidden","status":403,"code":"account_required"}
        """.utf8)
        let problem = try APIClient.decoder.decode(APIProblem.self, from: json)
        #expect(problem.status == 403)
        #expect(problem.isAccountRequired)
    }
}
