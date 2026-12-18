//
//  MetaLabel.swift
//  Matcha
//

import SwiftUI

struct MetaLabel: View {
    let kind: Kind

    @Environment(\.isOnPhoto) private var isOnPhoto

    init(_ kind: Kind) {
        self.kind = kind
    }

    var body: some View {
        HStack(spacing: .space100) {
            KindIcon(kind: kind)
                .accessibilityHidden(true)
            KindText(kind: kind)
                .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2Text)
        }
        .font(.matchaLabel)
        .accessibilityElement(children: .combine)
    }

    enum Kind {
        case rating(Double, reviews: Int?)
        case distance(Measurement<UnitLength>)
        case openNow
        case openUntil(DateComponents)
    }

    private struct KindIcon: View {
        let kind: Kind

        var body: some View {
            switch kind {
            case .rating:
                Image(systemName: "star.fill").foregroundStyle(.v2Butter).accessibilityHidden(true)
            case .distance:
                Image(systemName: "mappin").foregroundStyle(.v2Sky).accessibilityHidden(true)
            case .openNow, .openUntil:
                Circle().fill(.v2Matcha).frame(width: 8, height: 8)
            }
        }
    }

    private struct KindText: View {
        let kind: Kind

        var body: some View {
            switch kind {
            case .rating(let value, let reviews):
                let rated = String(
                    localized: "Rated \(value.formatted(.number.precision(.fractionLength(1))))",
                    comment: "VoiceOver: a restaurant's star rating, such as Rated 4.7"
                )
                if let reviews {
                    Text("\(value, format: .number.precision(.fractionLength(1))) (\(reviews, format: .number))")
                        .accessibilityLabel(
                            Text(
                                verbatim: [
                                    rated,
                                    String(
                                        localized: "\(reviews) reviews",
                                        comment: "VoiceOver: a restaurant's review count"),
                                ]
                                .joined(separator: ", ")))
                } else {
                    Text(value, format: .number.precision(.fractionLength(1)))
                        .accessibilityLabel(Text(verbatim: rated))
                }
            case .distance(let distance):
                Text(distance, format: .measurement(width: .abbreviated, usage: .asProvided))
            case .openNow:
                Text("Open now", comment: "Restaurant meta label: the place is open now")
            case .openUntil(let closing):
                let time =
                    Calendar.current.date(
                        bySettingHour: closing.hour ?? 0,
                        minute: closing.minute ?? 0,
                        second: 0,
                        of: .now
                    ) ?? .now
                Text("Open till \(time, format: .dateTime.hour().minute())")
            }
        }
    }
}

#Preview("Light") {
    VStack(alignment: .leading) {
        MetaLabel(.rating(4.7, reviews: 312))
        MetaLabel(.distance(Measurement(value: 0.6, unit: .kilometers)))
        MetaLabel(.openNow)
        MetaLabel(.openUntil(DateComponents(hour: 23, minute: 0)))
        GlassPill { MetaLabel(.openNow) }
            .padding()
            .background(.black)
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack(alignment: .leading) {
        MetaLabel(.rating(4.7, reviews: 312))
        MetaLabel(.distance(Measurement(value: 0.6, unit: .kilometers)))
        MetaLabel(.openNow)
        MetaLabel(.openUntil(DateComponents(hour: 23, minute: 0)))
        GlassPill { MetaLabel(.openNow) }
            .padding()
            .background(.black)
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    VStack(alignment: .leading) {
        MetaLabel(.rating(4.7, reviews: 312))
        MetaLabel(.distance(Measurement(value: 0.6, unit: .kilometers)))
        MetaLabel(.openUntil(DateComponents(hour: 23, minute: 0)))
    }
    .padding()
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
