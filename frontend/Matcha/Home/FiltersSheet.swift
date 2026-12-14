//
//  FiltersSheet.swift
//  Matcha
//

import SwiftUI

struct FiltersSheet: View {
    @Bindable var viewModel: DiscoverViewModel

    private let distances: [Double] = [0.5, 1, 2, 5]
    private let priceLevels = [1, 2, 3]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SheetHeader(
                    title: LocalizedStringResource("Filters", comment: "Filters sheet: title"),
                    actionTitle: LocalizedStringResource("Reset", comment: "Filters sheet: resets every filter"),
                    action: viewModel.resetFilters
                )

                FilterSection(title: Text("Distance", comment: "Filters sheet: section title")) {
                    ForEach(distances, id: \.self) { distance in
                        let title = Measurement(value: distance, unit: UnitLength.kilometers)
                            .formatted(.measurement(width: .abbreviated, usage: .asProvided))
                        ChipButton(
                            title: LocalizedStringResource(String.LocalizationValue(title)),
                            isSelected: viewModel.filters.distanceKm == distance
                        ) {
                            viewModel.filters.distanceKm = distance
                        }
                    }
                }

                FilterSection(title: Text("Price", comment: "Filters sheet: section title")) {
                    ForEach(priceLevels, id: \.self) { level in
                        let title = String(repeating: "€", count: level)
                        ChipButton(
                            title: LocalizedStringResource(String.LocalizationValue(title)),
                            isSelected: viewModel.filters.prices.contains(level)
                        ) {
                            if viewModel.filters.prices.contains(level) {
                                viewModel.filters.prices.remove(level)
                            } else {
                                viewModel.filters.prices.insert(level)
                            }
                        }
                    }
                }

                FilterSection(title: Text("When", comment: "Filters sheet: section title")) {
                    ChipButton(
                        title: LocalizedStringResource("Open now", comment: "Filters sheet: chip for places open now"),
                        isSelected: viewModel.filters.openNow
                    ) {
                        viewModel.filters.openNow.toggle()
                    }
                    ChipButton(
                        title: LocalizedStringResource("Late night", comment: "Filters sheet: late-night chip"),
                        isSelected: viewModel.filters.lateNight
                    ) {
                        viewModel.filters.lateNight.toggle()
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Dietary", comment: "Filters sheet: section title")
                        .font(.matchaTitleSmall)
                        .foregroundStyle(.v2Text)
                        .accessibilityAddTraits(.isHeader)
                    Toggle(isOn: $viewModel.filters.vegetarian) {
                        Text("Vegetarian", comment: "Filters sheet: dietary toggle")
                    }
                    Toggle(isOn: $viewModel.filters.vegan) {
                        Text("Vegan", comment: "Filters sheet: dietary toggle")
                    }
                    Toggle(isOn: $viewModel.filters.glutenFree) {
                        Text("Gluten-free", comment: "Filters sheet: dietary toggle")
                    }
                }
                .font(.matchaBodyStrong)
                .foregroundStyle(.v2Text)
                .tint(.v2Matcha)
            }
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                Task { await viewModel.applyFilters() }
            } label: {
                Text("Show places", comment: "Filters sheet: button that applies the filters")
            }
            .buttonStyle(.matchaPrimary)
            .padding(.horizontal, .screenMargin)
            .padding(.vertical, 12)
            .background(.v2Surface)
        }
        .presentationBackground(.v2Surface)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private struct FilterSection<Chips: View>: View {
        let title: Text
        @ViewBuilder let chips: Chips

        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                title
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.v2Text)
                    .accessibilityAddTraits(.isHeader)
                FlowLayout {
                    chips
                }
            }
        }
    }
}

#Preview("Light") {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            FiltersSheet(viewModel: DiscoverViewModel())
        }
}

#Preview("Dark") {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            FiltersSheet(viewModel: DiscoverViewModel())
        }
        .preferredColorScheme(.dark)
}
