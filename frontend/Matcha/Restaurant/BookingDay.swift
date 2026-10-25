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
            LocalizedStringResource("Today", comment: "Book a table: day chip and booking summary for today")
        } else if Calendar.current.isDateInTomorrow(id) {
            LocalizedStringResource("Tomorrow", comment: "Book a table: day chip and booking summary for tomorrow")
        } else {
            LocalizedStringResource(String.LocalizationValue(id.formatted(.dateTime.weekday(.abbreviated).day())))
        }
    }
}
