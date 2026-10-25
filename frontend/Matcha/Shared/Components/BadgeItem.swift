//
//  BadgeItem.swift
//  Matcha
//

import SwiftUI

struct BadgeItem: View {
    let stamp: PassportStamp

    @ScaledMetric(relativeTo: .title3) private var diameter = 64.0

    private var ring: Color { stamp.isEarned ? stamp.tint : .v2Line }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .strokeBorder(ring, lineWidth: 4)
                Circle()
                    .strokeBorder(ring, lineWidth: 2)
                    .padding(6)
                Text(verbatim: stamp.code)
                    .font(.matchaSection)
                    .foregroundStyle(stamp.isEarned ? stamp.tint : Color.v2Disabled)
                    .minimumScaleFactor(0.5)
                    .padding(8)
            }
            .frame(width: diameter, height: diameter)
            .accessibilityHidden(true)

            Text(verbatim: stamp.areaName)
                .font(.matchaCaption)
                .foregroundStyle(stamp.isEarned ? Color.v2Text : Color.v2Disabled)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            stamp.isEarned
                ? Text("\(stamp.areaName), stamp earned", comment: "Lisbon passport: an earned area stamp")
                : Text("\(stamp.areaName), locked", comment: "Lisbon passport: an area stamp not earned yet")
        )
    }
}

#Preview("Light") {
    HStack(alignment: .top) {
        ForEach(SampleData.rewardsSummary.stamps) { BadgeItem(stamp: $0) }
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    HStack(alignment: .top) {
        ForEach(SampleData.rewardsSummary.stamps) { BadgeItem(stamp: $0) }
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
