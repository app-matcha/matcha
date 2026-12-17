//
//  ListEnding.swift
//  Matcha
//

import SwiftUI

/// The end of a list page: what's left to visit on a ranked list, or a button to save every place on a tagged one.
struct ListEnding: View {
    let progress: ListProgress

    @Environment(SavedStore.self) private var savedStore

    private var list: PlaceList { progress.list }

    private var unsavedIDs: [Restaurant.ID] {
        list.places.map(\.restaurantID).filter { !savedStore.isSaved($0) }
    }

    private var remainingNames: String {
        progress.remaining.map(\.name).formatted(.list(type: .and))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
                .padding(.bottom, 16)
            switch list.kind {
            case .ranked:
                if progress.isComplete {
                    title(Text(
                        "All \(progress.total) visited",
                        comment: "Ranked list: end title once every place is visited"
                    ))
                    Text(verbatim: list.closing)
                        .font(.matchaBody)
                        .foregroundStyle(.v2Text2)
                } else {
                    title(Text(
                        "\(progress.remaining.count) to go",
                        comment: "Ranked list: end title; the value is how many places are left"
                    ))
                    Text(
                        "Still to visit: \(remainingNames). Visit them before the month ends and the badge is yours.",
                        comment: "Ranked list: end text; the value is the names of the places left to visit"
                    )
                    .font(.matchaBody)
                    .foregroundStyle(.v2Text2)
                }
            case .tagged:
                title(Text(verbatim: list.closing))
                Button {
                    for id in unsavedIDs.reversed() { savedStore.save(id) }
                } label: {
                    if unsavedIDs.isEmpty {
                        Text("All \(list.places.count) saved", comment: "Tagged list: button once every place is saved")
                    } else {
                        Text(
                            "Save all \(list.places.count) places",
                            comment: "Tagged list: button that saves every place on it"
                        )
                    }
                }
                .buttonStyle(.matchaPrimary)
                .disabled(unsavedIDs.isEmpty)
                .padding(.top, 8)
            }
        }
    }

    private func title(_ text: Text) -> some View {
        text
            .font(.matchaTitle)
            .foregroundStyle(.v2Text)
            .accessibilityAddTraits(.isHeader)
    }
}
