//
//  OpeningStatus.swift
//  Matcha
//

import Foundation

nonisolated enum OpeningStatus: Equatable {
    case open(closes: Int, reopens: Int?)
    case closingSoon(closes: Int)

    /// `weekday` is nil when it opens later today.
    case closed(opens: Int, weekday: Int?)

    init?(hours: [OpeningInterval], at date: Date) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = Self.timeZone
        let parts = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let weekday = parts.weekday, let hour = parts.hour, let minute = parts.minute else { return nil }
        self.init(hours: hours, weekday: (weekday + 5) % 7 + 1, minute: hour * 60 + minute)
    }

    init?(hours: [OpeningInterval], weekday: Int, minute: Int) {
        guard !hours.isEmpty else { return nil }
        let yesterday = (weekday + 5) % 7 + 1
        let today = hours.filter { $0.weekday == weekday }.sorted { $0.opens < $1.opens }
        var ends: [Int] = today.compactMap { interval in
            let end = interval.closes <= interval.opens ? interval.closes + 1440 : interval.closes
            return minute >= interval.opens && minute < end ? end : nil
        }
        let overnight = hours.filter { $0.weekday == yesterday && $0.closes < $0.opens && minute < $0.closes }
        for interval in overnight {
            ends.append(interval.closes)
        }
        if let end = ends.max() {
            if end - minute <= 60 {
                self = .closingSoon(closes: end)
            } else {
                self = .open(closes: end, reopens: today.first { $0.opens > end }?.opens)
            }
            return
        }
        if let next = today.first(where: { $0.opens > minute }) {
            self = .closed(opens: next.opens, weekday: nil)
            return
        }
        for offset in 1...7 {
            let day = (weekday + offset - 1) % 7 + 1
            let opens = hours.filter { $0.weekday == day }.map(\.opens)
            if let next = opens.min() {
                self = .closed(opens: next, weekday: day)
                return
            }
        }
        return nil
    }

    static let timeZone = TimeZone(identifier: "Europe/Lisbon") ?? .current

    /// "18:30" or "6:30 PM" as `locale` prefers, or "midnight" for 0 and 24:00.
    static func clock(_ minute: Int, locale: Locale = .autoupdatingCurrent) -> String {
        minute.isMultiple(of: 1440)
            ? String(localized: "midnight", comment: "Restaurant opening hours: closing time at 24:00")
            : time(minute, locale: locale)
    }

    static func range(_ interval: OpeningInterval, locale: Locale = .autoupdatingCurrent) -> String {
        let opens = time(interval.opens, locale: locale)
        let closes = time(interval.closes, locale: locale)
        return String(
            localized: "\(opens)–\(closes)",
            comment: "Restaurant opening hours: a time range, e.g. 12:00–15:30"
        )
    }

    private static func time(_ minute: Int, locale: Locale) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        // NOTE: a day without a daylight-saving change, so every minute exists.
        let midnight = calendar.date(from: DateComponents(year: 2026, month: 1, day: 5)) ?? .now
        return midnight.addingTimeInterval(Double(minute % 1440) * 60)
            .formatted(
                Date.FormatStyle(
                    date: .omitted, time: .shortened, locale: locale, calendar: calendar, timeZone: timeZone)
            )
    }
}
