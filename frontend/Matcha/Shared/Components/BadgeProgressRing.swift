//
//  BadgeProgressRing.swift
//  Matcha
//

import SwiftUI

/// A list's coin inside a ring split into one part per place; a part fills when its place is visited.
struct BadgeProgressRing: View {
    let badge: ListBadge
    let total: Int
    let visited: Int
    var size = 64.0

    var body: some View {
        ZStack {
            ForEach(0..<max(total, 1), id: \.self) { index in
                Circle()
                    .trim(from: start(of: index), to: end(of: index))
                    .stroke(
                        index < visited ? Color.v2Matcha : Color.white.opacity(0.7),
                        style: StrokeStyle(lineWidth: size * 0.07, lineCap: .round)
                    )
            }
            .rotationEffect(.degrees(-90))
            BadgeCoin(badge: badge)
                .padding(size * 0.14)
        }
        .frame(width: size, height: size)
        .accessibilityElement()
        .accessibilityLabel(
            Text(
                "\(visited) of \(total) visited",
                comment: "List badge progress: places visited out of the list's total"
            ))
    }

    private var segment: Double { 1 / Double(max(total, 1)) }
    private var gap: Double { total > 1 ? 0.05 : 0 }

    private func start(of index: Int) -> Double {
        Double(index) * segment + gap / 2
    }

    private func end(of index: Int) -> Double {
        Double(index + 1) * segment - gap / 2
    }
}

#if DEBUG
    #Preview("Light") {
        HStack {
            BadgeProgressRing(badge: SampleData.lists[0].badge, total: 5, visited: 2)
            BadgeProgressRing(badge: SampleData.lists[1].badge, total: 7, visited: 7, size: 96)
        }
        .padding()
        .background(.black)
    }

    #Preview("AX3") {
        BadgeProgressRing(badge: SampleData.lists[0].badge, total: 5, visited: 2)
            .padding()
            .background(.black)
            .dynamicTypeSize(.accessibility3)
    }
#endif
