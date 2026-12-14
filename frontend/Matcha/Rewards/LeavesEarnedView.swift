//
//  LeavesEarnedView.swift
//  Matcha
//

import SwiftUI

struct LeavesEarnedView: View {
    let leaves: Int
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shownLeaves = 0
    @State private var hasAppeared = false
    @ScaledMetric(relativeTo: .largeTitle) private var leafSize = 96.0

    private let balance = RewardsService().balance()
    private let goal = RewardsService().summary().newPlacesGoal

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Image(systemName: "leaf.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: leafSize, height: leafSize)
                        .foregroundStyle(.v2Matcha)
                        .accessibilityHidden(true)

                    VStack(spacing: 0) {
                        Text("+\(shownLeaves)", comment: "Leaves earned: the leaves just earned, such as +50")
                            .font(.custom("Nunito", size: 88, relativeTo: .largeTitle).weight(.black))
                            .contentTransition(.numericText(value: Double(shownLeaves)))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                        Text("leaves", comment: "Leaves earned: unit under the big count")
                            .font(.matchaHeadline)
                    }
                    .foregroundStyle(.v2MatchaText)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("+\(leaves) leaves", comment: "Leaves earned: spoken count"))

                    Text(
                        "Thanks for the review! Your taste ring just got sharper.",
                        comment: "Leaves earned: thank-you message after posting a review"
                    )
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                    .multilineTextAlignment(.center)

                    VStack(spacing: 12) {
                        Text(
                            "\(balance.cupsThisMonth) of \(goal) new places this month",
                            comment: "Leaves earned: monthly goal progress; the values are places visited and the goal"
                        )
                        .font(.matchaTitleSmall)
                        .foregroundStyle(.v2Text)
                        .multilineTextAlignment(.center)
                        CupProgress(filled: balance.cupsThisMonth, total: goal)
                            .frame(maxWidth: 260)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(.v2Surface, in: .rect(cornerRadius: 20))
                    .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(.v2Line, lineWidth: 2) }
                }
                .padding(.horizontal, .screenMargin)
                .padding(.vertical, 24)
            }
            .defaultScrollAnchor(.center, for: .alignment)
            .scrollBounceBehavior(.basedOnSize)
            .background(.v2Bg)
            .safeAreaInset(edge: .bottom) {
                Button(action: onDone) {
                    Text("Nice!", comment: "Leaves earned: primary button that closes it and returns to Rewards")
                }
                .buttonStyle(.matchaPrimary)
                .padding(.horizontal, .screenMargin)
                .padding(.bottom, 12)
                .background(.v2Bg)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: onDone) {
                        Label {
                            Text("Close", comment: "Leaves earned: button that closes the reward")
                        } icon: {
                            Image(systemName: "xmark")
                        }
                    }
                }
            }
        }
        .onAppear {
            hasAppeared = true
            if reduceMotion {
                shownLeaves = leaves
            } else {
                withAnimation(.easeOut(duration: 0.6)) { shownLeaves = leaves }
            }
        }
        .sensoryFeedback(.success, trigger: hasAppeared)
    }
}

#Preview("Light") {
    LeavesEarnedView(leaves: 50) {}
}

#Preview("Dark") {
    LeavesEarnedView(leaves: 50) {}
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    LeavesEarnedView(leaves: 50) {}
        .dynamicTypeSize(.accessibility3)
}
