//
//  OpeningHoursRow.swift
//  Matcha
//

import SwiftUI

struct OpeningHoursRow: View {
    let hours: [OpeningInterval]
    let status: OpeningStatus

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.snappy) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(tint)
                        .accessibilityHidden(true)
                    StatusText(status: status)
                        .foregroundStyle(tint)
                    Image(systemName: "chevron.down")
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .font(.matchaBodyStrong)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(
                isExpanded
                    ? Text("Expanded", comment: "Restaurant detail: VoiceOver state of the weekly hours when shown")
                    : Text("Collapsed", comment: "Restaurant detail: VoiceOver state of the weekly hours when hidden")
            )
            .accessibilityHint(
                Text(
                    "Shows the opening hours for the week",
                    comment: "Restaurant detail: hint on the opening state"
                ))

            if isExpanded {
                WeekHours(hours: hours)
            }
        }
    }

    private var tint: Color {
        switch status {
        case .open: .v2MatchaText
        case .closingSoon: .v2ButterText
        case .closed: .v2Text2
        }
    }

    private struct StatusText: View {
        let status: OpeningStatus

        var body: some View {
            switch status {
            case .open(let closes, let reopens?):
                Text(
                    "Open till \(OpeningStatus.clock(closes)) · back at \(OpeningStatus.clock(reopens))",
                    comment: "Restaurant detail: open now, then a break; the values are times"
                )
            case .open(let closes, nil):
                Text(
                    "Open till \(OpeningStatus.clock(closes))",
                    comment: "Restaurant detail: open now; the value is a time"
                )
            case .closingSoon(let closes):
                Text(
                    "Closing soon · \(OpeningStatus.clock(closes))",
                    comment: "Restaurant detail: closes within the hour; the value is a time"
                )
            case .closed(let opens, nil):
                Text(
                    "Closed · opens at \(OpeningStatus.clock(opens))",
                    comment: "Restaurant detail: closed now, opens later today; the value is a time"
                )
            case .closed(let opens, let weekday?):
                Text(
                    "Closed · opens \(WeekHours.dayName(weekday)) at \(OpeningStatus.clock(opens))",
                    comment: "Restaurant detail: closed now, opens on another day; the values are a weekday and a time"
                )
            }
        }
    }
}

private struct WeekHours: View {
    let hours: [OpeningInterval]

    var body: some View {
        let today = Self.today
        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
            ForEach(1...7, id: \.self) { weekday in
                let intervals = hours.filter { $0.weekday == weekday }.sorted { $0.opens < $1.opens }
                GridRow {
                    Text(Self.dayName(weekday))
                        .foregroundStyle(.v2Text)
                    Group {
                        if intervals.isEmpty {
                            Text("Closed", comment: "Restaurant detail: weekly hours, a day it doesn't open")
                                .foregroundStyle(.v2Text2)
                        } else {
                            Text(verbatim: intervals.map { OpeningStatus.range($0) }.joined(separator: ", "))
                                .foregroundStyle(.v2Text)
                        }
                    }
                    .gridColumnAlignment(.trailing)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .font(weekday == today ? .matchaBodyStrong.bold() : .matchaBody)
            }
        }
        .padding(.leading, 36)
    }

    static var today: Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = OpeningStatus.timeZone
        return (calendar.component(.weekday, from: .now) + 5) % 7 + 1
    }

    static func dayName(_ weekday: Int) -> String {
        Calendar.current.standaloneWeekdaySymbols[weekday % 7]
    }
}

#Preview {
    let hours = (1...6)
        .flatMap { weekday in
            [
                OpeningInterval(weekday: weekday, opens: 720, closes: 930),
                OpeningInterval(weekday: weekday, opens: 1110, closes: 1380),
            ]
        }
    VStack(alignment: .leading, spacing: 24) {
        OpeningHoursRow(hours: hours, status: .open(closes: 930, reopens: 1110))
        OpeningHoursRow(hours: hours, status: .closingSoon(closes: 930))
        OpeningHoursRow(hours: hours, status: .closed(opens: 1110, weekday: nil))
    }
    .padding()
}
