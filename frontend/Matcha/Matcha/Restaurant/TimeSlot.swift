//
//  TimeSlot.swift
//  Matcha
//

import Foundation

nonisolated struct TimeSlot: Identifiable, Hashable {
    /// Hour and minute only; combine with a day through `date(on:)`.
    let id: DateComponents
    let isAvailable: Bool

    var title: LocalizedStringResource {
        LocalizedStringResource(String.LocalizationValue(date(on: .now).formatted(.dateTime.hour().minute())))
    }

    func date(on day: Date) -> Date {
        Calendar.current.date(bySettingHour: id.hour ?? 0, minute: id.minute ?? 0, second: 0, of: day) ?? day
    }
}
