//
//  Fixture.swift
//  MatchaTests
//

/// JSON the backend sends, with only the fields a test cares about beyond the required ones.
enum Fixture {
    /// A restaurant card; `extra` adds fields, starting with a comma.
    static func card(_ id: String, name: String = "Tasca", extra: String = "") -> String {
        #"{"id":"\#(id)","name":"\#(name)","photo_urls":[],"match_reasons":[]\#(extra)}"#
    }

    /// A restaurant's page: a card and the lists only the page has.
    static func detail(_ id: String, name: String = "Tasca", extra: String = "") -> String {
        card(id, name: name, extra: #","hours":[],"dishes":[],"menu_photo_urls":[]"# + extra)
    }

    static func deck(_ ids: [String]) -> String {
        let cards = ids.map { card($0) }.joined(separator: ",")
        return #"{"deck_id":"5f0c2b3e-2a8d-4d2b-9a57-1c1f2a3b4c5d","cards":[\#(cards)]}"#
    }
}
