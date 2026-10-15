//
//  BookTableSheet.swift
//  Matcha
//

import SwiftUI

struct BookTableSheet: View {
    let onBooked: (Booking) -> Void

    @State private var viewModel: BookTableViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(restaurant: Restaurant, rescheduling: Booking? = nil, onBooked: @escaping (Booking) -> Void) {
        self.onBooked = onBooked
        _viewModel = State(initialValue: BookTableViewModel(restaurant: restaurant, rescheduling: rescheduling))
    }

    var body: some View {
        let reserveButton = Button(action: reserve) {
            Text(viewModel.primaryTitle)
        }
        .buttonStyle(.matchaPrimary)
        .disabled(!viewModel.canReserve)

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SheetHeader(title: "Book a table", actionTitle: "Close") { dismiss() }
                    .disabled(viewModel.isReserving)

                VStack(alignment: .leading, spacing: 12) {
                    Text("People", comment: "Book a table: section label above the party size stepper")
                        .font(.matchaTitleSmall)
                        .foregroundStyle(.v2Text)
                    Stepper(value: $viewModel.people, in: 1...20) {
                        Text(viewModel.people, format: .number)
                            .font(.matchaHeadline)
                            .foregroundStyle(.v2Text)
                    }
                    .accessibilityLabel(Text("People", comment: "Book a table: party size stepper"))
                    .accessibilityValue(Text("\(viewModel.people) people", comment: "Book a table: party size"))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Day", comment: "Book a table: section label above the day chips")
                        .font(.matchaTitleSmall)
                        .foregroundStyle(.v2Text)
                    FlowLayout {
                        ForEach(viewModel.days) { day in
                            ChipButton(title: day.title, isSelected: day == viewModel.selectedDay) {
                                viewModel.selectedDay = day
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Time", comment: "Book a table: section label above the time chips")
                        .font(.matchaTitleSmall)
                        .foregroundStyle(.v2Text)
                    FlowLayout {
                        ForEach(viewModel.slots) { slot in
                            ChipButton(title: slot.title, isSelected: slot == viewModel.selectedSlot) {
                                viewModel.selectedSlot = slot
                            }
                            .disabled(!slot.isAvailable)
                            .opacity(slot.isAvailable ? 1 : 0.5)
                        }
                    }
                }

                if viewModel.isFullyBooked {
                    FullyBookedNotice()
                }

                // NOTE: At accessibility sizes a pinned button would cover most of the sheet, so it scrolls.
                if dynamicTypeSize.isAccessibilitySize {
                    reserveButton
                }
            }
            .padding(24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            if !dynamicTypeSize.isAccessibilitySize {
                reserveButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
            }
        }
        .task(id: viewModel.selectedDay) {
            await viewModel.loadSlots()
        }
        .tint(.v2SkyText)
        // NOTE: the fully booked notice doesn't fit at the medium height.
        .presentationDetents(
            dynamicTypeSize.isAccessibilitySize || viewModel.isFullyBooked ? [.large] : [.medium, .large]
        )
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(viewModel.isReserving)
    }

    private func reserve() {
        Task {
            // NOTE: the sample service fails only on cancellation; no booking error state is designed.
            guard let booking = try? await viewModel.reserve() else { return }
            onBooked(booking)
        }
    }

    private struct FullyBookedNotice: View {
        var body: some View {
            InlineNotice(
                systemImage: "calendar.badge.exclamationmark",
                message: LocalizedStringResource(
                    "Fully booked tonight. Try tomorrow or join the waitlist.",
                    comment: "Book a table: notice when no time is free on the chosen day"
                )
            )
        }
    }
}

#Preview {
    Text(verbatim: "Detail")
        .sheet(isPresented: .constant(true)) {
            BookTableSheet(restaurant: SampleData.restaurants[0]) { _ in }
        }
}

#Preview("Dark") {
    Text(verbatim: "Detail")
        .sheet(isPresented: .constant(true)) {
            BookTableSheet(restaurant: SampleData.restaurants[0]) { _ in }
        }
        .preferredColorScheme(.dark)
}
