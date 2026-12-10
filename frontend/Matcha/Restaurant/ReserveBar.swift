//
//  ReserveBar.swift
//  Matcha
//

import SwiftUI

struct ReserveBar: View {
    let takesBookingsOnTheFork: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 16))
        layout {
            if takesBookingsOnTheFork {
                VStack(alignment: .leading) {
                    Text("Bookings on", comment: "Restaurant detail: reserve bar kicker above the booking site name")
                        .font(.matchaCaption)
                        .foregroundStyle(.v2Text2)
                    Text(verbatim: "TheFork")
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2MatchaText)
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
    ReserveBar(takesBookingsOnTheFork: true) {}
}

#Preview("Dark") {
    ReserveBar(takesBookingsOnTheFork: true) {}
        .preferredColorScheme(.dark)
}
