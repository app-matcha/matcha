//
//  BookingDay.swift
//  Matcha
//

import Foundation

nonisolated struct BookingDay: Identifiable, Hashable {
    /// The start of the day.
    let id: Date

    var title: LocalizedStringResource {
        if Calendar.current.isDateInToday(id) {
            LocalizedStringResource("Today", comment: "Check in: booking summary day for today")
        } else if Calendar.current.isDateInTomorrow(id) {
            LocalizedStringResource("Tomorrow", comment: "Check in: booking summary day for tomorrow")
        } else {
            LocalizedStringResource(String.LocalizationValue(id.formatted(.dateTime.weekday(.abbreviated).day())))
        }
    }
}
