//
//  MatchView.swift
//  Matcha
//

import SwiftUI

struct MatchView: View {
    @Bindable var viewModel: DiscoverViewModel
    let restaurant: Restaurant
    let onBook: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var hasAppeared = false
    @ScaledMetric(relativeTo: .largeTitle) private var illustrationHeight = 180.0

    var body: some View {
        NavigationStack {
            screen
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(role: .close) { dismiss() }
                            .tint(.v2Text)
                    }
                }
                .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        }
    }

    private var screen: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(.spotMatch)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: illustrationHeight)
                    .accessibilityHidden(true)

                Text("It’s a Matcha!", comment: "Match screen: title after liking a strongly matching place")
                    .font(.matchaDisplay)
                    .foregroundStyle(.v2PrimaryText)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                RestaurantCard(restaurant: restaurant)

                Button {
                    viewModel.isWhyPresented = true
                } label: {
                    VStack(alignment: .leading, spacing: 12) {
                        MatchSummary(restaurant: restaurant)
                        HStack(spacing: 4) {
                            Text(
                                "Why This Match?",
                                comment: "Match screen: link under the reasons that opens all of them"
                            )
                            Image(systemName: "chevron.forward")
                                .accessibilityHidden(true)
                        }
                        .font(.matchaLabel)
                        .foregroundStyle(.v2SkyText)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityHint(
                    Text("Shows why this place matches you", comment: "Match screen: VoiceOver hint on the reasons")
                )
            }
            .padding(.horizontal, .screenMargin)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                Button {
                    onBook()
                } label: {
                    Text("Book a Table", comment: "Match screen: primary button that books the matched place")
                }
                .buttonStyle(.matchaPrimary)

                Button {
                    dismiss()
                } label: {
                    Text("Keep Swiping", comment: "Match screen: secondary button that returns to the deck")
                }
                .buttonStyle(.matchaSecondary)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.bottom, 12)
        }
        .background(.v2Bg)
        .onAppear { hasAppeared = true }
        .sensoryFeedback(.success, trigger: hasAppeared)
        .sheet(isPresented: $viewModel.isWhyPresented) {
            WhyMatchSheet(
                restaurant: restaurant,
                onDone: { viewModel.isWhyPresented = false },
                onShowFewer: { viewModel.showFewer(like: restaurant) }
            )
        }
    }

    private struct MatchSummary: View {
        let restaurant: Restaurant

        @Environment(\.dynamicTypeSize) private var dynamicTypeSize

        var body: some View {
            let layout =
                dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
                : AnyLayout(HStackLayout(spacing: 16))
            layout {
                TasteRing(percent: restaurant.tasteFit ?? 0, size: .large)
                VStack(alignment: .leading, spacing: 12) {
                    if let highlight = restaurant.highlight {
                        MatchReasonRow(kind: .liked, text: Text(highlight))
                    }
                    if let distance = restaurant.distance?
                        .formatted(
                            .measurement(width: .abbreviated, usage: .asProvided)
                        )
                    {
                        MatchReasonRow(
                            kind: .distance,
                            text: Text("\(distance) away", comment: "Match screen: distance reason, such as 0.9 km")
                        )
                    }
                    if let closesAt = restaurant.closesAt {
                        let time =
                            Calendar.current.date(
                                bySettingHour: closesAt.hour ?? 0,
                                minute: closesAt.minute ?? 0,
                                second: 0,
                                of: .now
                            ) ?? .now
                        MatchReasonRow(
                            kind: .openUntil,
                            text: Text(
                                "Open till \(time, format: .dateTime.hour().minute())",
                                comment: "Match screen: closing time reason"
                            )
                        )
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
    }
}

#Preview("Light") {
    if let restaurant = SampleData.restaurants.dropFirst().first {
        MatchView(viewModel: DiscoverViewModel(), restaurant: restaurant) {}
    }
}

#Preview("Dark") {
    if let restaurant = SampleData.restaurants.dropFirst().first {
        MatchView(viewModel: DiscoverViewModel(), restaurant: restaurant) {}
            .preferredColorScheme(.dark)
    }
}

#Preview("AX3") {
    if let restaurant = SampleData.restaurants.dropFirst().first {
        MatchView(viewModel: DiscoverViewModel(), restaurant: restaurant) {}
            .dynamicTypeSize(.accessibility3)
    }
}
