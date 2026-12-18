//
//  LocalTime.swift
//  Matcha
//

import Foundation

/// A local time the API sends as `HH:mm`; `24:00` is midnight at the end of the day.
nonisolated struct LocalTime: Decodable, Hashable, Sendable {
    let hour: Int
    let minute: Int

    /// Minutes after midnight, 1440 for `24:00`.
    var minutes: Int { hour * 60 + minute }

    /// The time of day, with `24:00` as midnight.
    var components: DateComponents { DateComponents(hour: hour % 24, minute: minute) }

    init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard let match = text.wholeMatch(of: /(\d{2}):(\d{2})/),
            let hour = Int(match.1),
            let minute = Int(match.2),
            (0...24).contains(hour),
            (0..<60).contains(minute)
        else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Not an HH:mm time: \(text)")
        }
        self.init(hour: hour, minute: minute)
    }
}
