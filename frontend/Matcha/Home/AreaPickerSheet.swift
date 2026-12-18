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
                        Spacer()
                        if viewModel.isNearby {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                                .accessibilityHidden(true)
                        }
                    }
                }
                .accessibilityAddTraits(viewModel.isNearby ? .isSelected : [])
                .listRowBackground(Color.clear)

                Section {
                    Picker(selection: selectedAreaID) {
                        ForEach(viewModel.areas) { area in
                            Text(verbatim: area.name)
                                .tag(area.id as Area.ID?)
                                .listRowBackground(Color.clear)
                        }
                    } label: {
                        neighbourhoodHeader
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    neighbourhoodHeader
                }
            }
            .listStyle(.plain)
            // NOTE: the list and its rows are clear so the sheet's Liquid Glass shows through; a fill hides it.
            .scrollContentBackground(.hidden)
            .navigationTitle(Text("Where Are You Eating?", comment: "Area picker sheet: title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { viewModel.areaPicker.isPresented = false }
                        .tint(.v2Text)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var neighbourhoodHeader: Text {
        Text(
            "Or pick a neighbourhood",
            comment: "Area picker sheet: header above the list of areas, under Use my location"
        )
    }

    /// Nil while the deck follows the user's location, so no neighbourhood is checked.
    private var selectedAreaID: Binding<Area.ID?> {
        Binding {
            viewModel.isNearby ? nil : viewModel.selectedArea?.id
        } set: { id in
            guard let area = viewModel.areas.first(where: { $0.id == id }) else { return }
            Task { await viewModel.selectArea(area) }
        }
    }
}

#if DEBUG
    #Preview("Light") {
        Color.clear
            .sheet(isPresented: .constant(true)) {
                AreaPickerSheet(viewModel: DiscoverViewModel.sample())
            }
    }

    #Preview("Dark") {
        Color.clear
            .sheet(isPresented: .constant(true)) {
                AreaPickerSheet(viewModel: DiscoverViewModel.sample())
            }
            .preferredColorScheme(.dark)
    }
#endif
