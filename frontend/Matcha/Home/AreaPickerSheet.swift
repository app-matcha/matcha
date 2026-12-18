//
//  AreaPickerSheet.swift
//  Matcha
//

import SwiftUI

struct AreaPickerSheet: View {
    let viewModel: DiscoverViewModel

    var body: some View {
        NavigationStack {
            List {
                Button {
                    Task { await viewModel.useMyLocation() }
                } label: {
                    HStack {
                        Label {
                            Text(
                                "Use My Location",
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
                .listRowBackground(Color.clear)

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
                        .listRowBackground(Color.clear)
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
            // NOTE: the list and its rows are clear so the sheet's Liquid Glass shows through; a fill hides it.
            .scrollContentBackground(.hidden)
            .navigationTitle(Text("Where Are You Eating?", comment: "Area picker sheet: title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { viewModel.isAreaPickerPresented = false }
                        .tint(.v2Text)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private struct SelectedMark: View {
        var body: some View {
            Image(systemName: "checkmark")
                .font(.matchaBodyStrong)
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
