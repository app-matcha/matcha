//
//  WhyMatchSheet.swift
//  Matcha
//

import SwiftUI

struct WhyMatchSheet: View {
    let restaurant: Restaurant
    let onDone: () -> Void
    let onShowFewer: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SheetHeader(
                    title: LocalizedStringResource("Why this match?", comment: "Why this match sheet: title"),
                    actionTitle: LocalizedStringResource("Done", comment: "Why this match sheet: closes it"),
                    action: onDone
                )

                TasteMatchSummary(
                    percent: restaurant.tasteFit ?? 0,
                    title: Text("A strong match", comment: "Why this match sheet: summary title"),
                    message: Text(
                        "Based only on what you do in Matcha. Never shared with restaurants.",
                        comment: "Why this match sheet: privacy note on how the match is worked out"
                    ),
                    isLarge: true
                )

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(restaurant.matchReasons) { reason in
                        MatchReasonRow(kind: reason.kind, text: Text(reason.text))
                    }
                }

                Button(action: onShowFewer) {
                    Label {
                        Text(
                            "Not for me? Show fewer like this",
                            comment: "Why this match sheet: button that asks for fewer places like this one"
                        )
                    } icon: {
                        Image(systemName: "hand.thumbsdown")
                    }
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.v2Subtle, in: .rect(cornerRadius: 16))
                    .contentShape(.rect(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 24)
        }
        .presentationBackground(.v2Surface)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

#Preview("Light") {
    if let restaurant = SampleData.restaurants.dropFirst().first {
        Color.clear
            .sheet(isPresented: .constant(true)) {
                WhyMatchSheet(restaurant: restaurant, onDone: {}, onShowFewer: {})
            }
    }
}

#Preview("Dark") {
    if let restaurant = SampleData.restaurants.dropFirst().first {
        Color.clear
            .sheet(isPresented: .constant(true)) {
                WhyMatchSheet(restaurant: restaurant, onDone: {}, onShowFewer: {})
            }
            .preferredColorScheme(.dark)
    }
}
