//
//  ReserveBar.swift
//  Matcha
//

import SwiftUI

struct ReserveBar: View {
    let slot: TimeSlot?
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 16))
        layout {
            if let slot {
                VStack(alignment: .leading) {
                    Text("Tonight", comment: "Restaurant detail: reserve bar kicker above the next free time")
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                    Text(
                        "\(slot.date(on: .now), format: .dateTime.hour().minute()) available",
                        comment: "Restaurant detail: reserve bar; the value is the next free time tonight"
                    )
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2Text)
                }
                .accessibilityElement(children: .combine)
            }
            Button(action: action) {
                Text("Book a table", comment: "Restaurant detail: reserve bar button that opens the booking sheet")
            }
            .buttonStyle(.matchaPrimary)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(.v2Surface)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(.v2Line)
                .frame(height: 2)
        }
    }
}

#Preview {
    ReserveBar(slot: TimeSlot(id: DateComponents(hour: 20, minute: 30), isAvailable: true)) {}
}

#Preview("Dark") {
    ReserveBar(slot: TimeSlot(id: DateComponents(hour: 20, minute: 30), isAvailable: true)) {}
        .preferredColorScheme(.dark)
}
