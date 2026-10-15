//
//  RewardTaskCard.swift
//  Matcha
//

import SwiftUI

struct RewardTaskCard: View {
    let task: RewardTask

    @ScaledMetric(relativeTo: .headline) private var ringSize = 48.0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var icon: (name: String, color: Color) {
        switch task.id {
        case .review: ("star.fill", .v2Butter)
        case .bookWithFriends: ("person.2.fill", .v2Sky)
        case .checkIn: ("mappin", .v2Primary)
        }
    }

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 16))
        layout {
            ZStack {
                Circle()
                    .stroke(.v2Line, lineWidth: 4)
                Circle()
                    .trim(from: 0, to: task.progress)
                    .stroke(.v2Matcha, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: icon.name)
                    .font(.matchaLabel)
                    .foregroundStyle(icon.color)
            }
            .padding(2)
            .frame(width: ringSize, height: ringSize)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                Text(task.status)
                    .font(.matchaCaption)
                    .foregroundStyle(.v2Text2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 4) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(task.isDone ? Color.v2Disabled : Color.v2Matcha)
                    .accessibilityHidden(true)
                Text("+\(task.leaves)", comment: "Rewards: leaves a task earns")
                    .foregroundStyle(task.isDone ? Color.v2Disabled : Color.v2MatchaText)
            }
            .font(.matchaLabel)
            .fixedSize()
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    VStack(spacing: 20) {
        ForEach(SampleData.rewardsSummary.tasks) { RewardTaskCard(task: $0) }
    }
    .padding()
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack(spacing: 20) {
        ForEach(SampleData.rewardsSummary.tasks) { RewardTaskCard(task: $0) }
    }
    .padding()
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}

#Preview("AX3") {
    VStack(spacing: 20) {
        ForEach(SampleData.rewardsSummary.tasks) { RewardTaskCard(task: $0) }
    }
    .padding()
    .background(.v2Bg)
    .dynamicTypeSize(.accessibility3)
}
