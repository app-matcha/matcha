//
//  LisbonPassportSection.swift
//  Matcha
//

import SwiftUI

struct LisbonPassportSection: View {
    let stamps: [PassportStamp]
    let total: Int

    @ScaledMetric(relativeTo: .title3) private var minimumColumnWidth = 72.0

    var body: some View {
        let earned = stamps.filter(\.isEarned).count
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                title: LocalizedStringResource("Lisbon passport", comment: "Rewards and Profile: section title"),
                trailing: Text("\(earned) / \(total)", comment: "Lisbon passport: stamps earned out of the total")
            )
            LazyVGrid(columns: [GridItem(.adaptive(minimum: minimumColumnWidth), alignment: .top)], spacing: 16) {
                ForEach(stamps) { BadgeItem(stamp: $0) }
            }
        }
    }
}

#Preview("Light") {
    LisbonPassportSection(stamps: SampleData.rewardsSummary.stamps, total: 12)
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    LisbonPassportSection(stamps: SampleData.rewardsSummary.stamps, total: 12)
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    LisbonPassportSection(stamps: SampleData.rewardsSummary.stamps, total: 12)
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
