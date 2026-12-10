//
//  AreaPickerSheet.swift
//  Matcha
//

import SwiftUI

struct AreaPickerSheet: View {
    let viewModel: DiscoverViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SheetHeader(
                title: LocalizedStringResource("Where are you eating?", comment: "Area picker sheet: title"),
                actionTitle: LocalizedStringResource("Done", comment: "Area picker sheet: closes it"),
                action: { viewModel.isAreaPickerPresented = false }
            )
            .padding(.horizontal, 24)
            .padding(.top, 24)

            List {
                Button {
                    // NOTE: no CoreLocation yet; the nearest sample area stands in for the user's location.
                    let measured = viewModel.areas.compactMap { area in area.distance.map { (area, $0) } }
                    if let nearest = measured.min(by: { $0.1 < $1.1 })?.0 {
                        Task { await viewModel.selectArea(nearest) }
                    }
                } label: {
                    Label {
                        Text("Use my location", comment: "Area picker sheet: row that picks the area nearest the user")
                    } icon: {
                        Image(systemName: "location.fill")
                    }
                    .font(.matchaBodyStrong)
                    .foregroundStyle(.v2SkyText)
                }
                .listRowBackground(Color.v2Surface)

                ForEach(viewModel.areas) { area in
                    let isSelected = area.id == viewModel.selectedArea?.id
                    Button {
                        Task { await viewModel.selectArea(area) }
                    } label: {
                        HStack {
                            Text(verbatim: area.name)
                                .font(.matchaBodyStrong)
                                .foregroundStyle(.v2Text)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            if let distance = area.distance {
                                Text(distance, format: .measurement(width: .abbreviated, usage: .asProvided))
                                    .font(.matchaLabel)
                                    .foregroundStyle(.v2Text2)
                            }
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.v2Sky)
                                    .accessibilityHidden(true)
                            }
                        }
                        .contentShape(.rect)
                    }
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .listRowBackground(Color.v2Surface)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .presentationBackground(.v2Surface)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

#Preview("Light") {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            AreaPickerSheet(viewModel: DiscoverViewModel())
        }
}

#Preview("Dark") {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            AreaPickerSheet(viewModel: DiscoverViewModel())
        }
        .preferredColorScheme(.dark)
}
