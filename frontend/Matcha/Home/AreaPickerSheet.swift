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
            .padding(.horizontal, .screenMargin)
            .padding(.top, 24)

            List {
                Button {
                    Task { await viewModel.useMyLocation() }
                } label: {
                    HStack {
                        Label {
                            Text(
                                "Use my location",
                                comment: "Area picker sheet: row that picks the area nearest the user"
                            )
                        } icon: {
                            Image(systemName: "location.fill")
                        }
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2SkyText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if viewModel.isNearby {
                            SelectedMark()
                        }
                    }
                    .contentShape(.rect)
                }
                .accessibilityAddTraits(viewModel.isNearby ? .isSelected : [])
                .listRowBackground(Color.v2Surface)

                Section {
                    ForEach(viewModel.areas) { area in
                        let isSelected = !viewModel.isNearby && area.id == viewModel.selectedArea?.id
                        Button {
                            Task { await viewModel.selectArea(area) }
                        } label: {
                            HStack {
                                Text(verbatim: area.name)
                                    .font(.matchaBodyStrong)
                                    .foregroundStyle(.v2Text)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                if isSelected {
                                    SelectedMark()
                                }
                            }
                            .contentShape(.rect)
                        }
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                        .listRowBackground(Color.v2Surface)
                    }
                } header: {
                    Text(
                        "Or pick a neighbourhood",
                        comment: "Area picker sheet: header above the list of areas, under Use my location"
                    )
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .presentationBackground(.v2Surface)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private struct SelectedMark: View {
        var body: some View {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.v2Sky)
                .accessibilityHidden(true)
        }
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
