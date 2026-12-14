//
//  RewardsView.swift
//  Matcha
//

import SwiftUI

struct RewardsView: View {
    @State private var path: [RewardsRoute] = []
    @State private var gatedRoute: RewardsRoute?
    @Environment(AccountStore.self) private var account

    private let balance = RewardsService().balance()
    private let summary = RewardsService().summary()

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                ScreenHeader(title: LocalizedStringResource("Rewards", comment: "Rewards tab: screen title")) {
                    PointsPill(leaves: balance.leaves)
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        MonthlyGoalCard(summary: summary)
                        LisbonPassportSection(stamps: summary.stamps, total: summary.stampTotal)
                        VStack(alignment: .leading, spacing: 20) {
                            SectionHeader(title: LocalizedStringResource(
                                "Earn leaves",
                                comment: "Rewards: section title above the tasks that earn leaves"
                            ))
                            ForEach(summary.tasks) { task in
                                if let route = route(for: task) {
                                    Button {
                                        open(route)
                                    } label: {
                                        RewardTaskCard(task: task)
                                    }
                                    .buttonStyle(.plain)
                                } else {
                                    RewardTaskCard(task: task)
                                }
                            }
                        }
                    }
                    .padding([.horizontal, .bottom], .screenMargin)
                }
            }
            .background(.v2Bg)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: RewardsRoute.self) { route in
                switch route {
                case .checkIn(let restaurantID):
                    CheckInView(restaurantID: restaurantID) {
                        path.append(.writeReview(restaurantID))
                    }
                case .writeReview(let restaurantID):
                    WriteReviewView(restaurantID: restaurantID) {
                        path = []
                    }
                }
            }
            .sheet(item: $gatedRoute) { route in
                AccountPromptSheet(gate: route.accountGate) {
                    gatedRoute = nil
                    path.append(route)
                }
            }
        }
    }

    /// Check-ins and reviews need an account; a guest is asked first.
    private func open(_ route: RewardsRoute) {
        if account.isGuest {
            gatedRoute = route
        } else {
            path.append(route)
        }
    }

    private func route(for task: RewardTask) -> RewardsRoute? {
        switch task.id {
        case .review: .writeReview("forno-da-graca")
        case .checkIn: .checkIn("forno-da-graca")
        case .bookWithFriends: nil
        }
    }
}

#Preview("Light") {
    RewardsView()
        .environment(AccountStore())
}

#Preview("Dark") {
    RewardsView()
        .environment(AccountStore())
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    RewardsView()
        .environment(AccountStore())
        .dynamicTypeSize(.accessibility3)
}
