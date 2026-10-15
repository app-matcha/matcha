//
//  MonthlyGoalCard.swift
//  Matcha
//

import SwiftUI

struct MonthlyGoalCard: View {
    let summary: RewardsSummary

    var body: some View {
        let remaining = max(summary.newPlacesGoal - summary.newPlaces, 0)
        VStack(alignment: .leading, spacing: 12) {
            Text(summary.month, format: .dateTime.month(.wide))
                .font(.matchaKicker)
                .textCase(.uppercase)
                .tracking(1.44)
                .foregroundStyle(.v2Text2)
            Text(
                "\(summary.newPlaces) of \(summary.newPlacesGoal) new places",
                comment: "Rewards: monthly goal; the values are places visited and the goal"
            )
            .font(.matchaHeadline)
            .foregroundStyle(.v2Text)
            CupProgress(filled: summary.newPlaces, total: summary.newPlacesGoal)
            let hint = Text(
                "Fill \(remaining) more cups for",
                comment: "Rewards: monthly goal hint, followed by a leaf and the bonus, such as +200"
            )
            .foregroundStyle(.v2Text2)
            let bonus = HStack(spacing: 4) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(.v2Matcha)
                    .accessibilityHidden(true)
                Text("+\(summary.goalBonus)", comment: "Rewards: monthly goal bonus in leaves")
                    .foregroundStyle(.v2MatchaText)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 4) {
                    hint
                    bonus
                }
                VStack(alignment: .leading, spacing: 4) {
                    hint
                    bonus
                }
            }
            .font(.matchaLabel)
            .accessibilityElement(children: .combine)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.v2Surface, in: .rect(cornerRadius: 24))
        .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(.v2Line, lineWidth: 2) }
    }
}

#Preview("Light") {
    MonthlyGoalCard(summary: SampleData.rewardsSummary)
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    MonthlyGoalCard(summary: SampleData.rewardsSummary)
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    MonthlyGoalCard(summary: SampleData.rewardsSummary)
        .padding()
        .background(.v2Bg)
        .dynamicTypeSize(.accessibility3)
}
