//
//  SavedCategoryChips.swift
//  Matcha
//

import SwiftUI

struct SavedCategoryChips: View {
    let cuisines: [String]
    @Binding var selectedCuisine: String?

    var body: some View {
        ScrollView(.horizontal) {
            HStack {
                ChipButton(
                    title: LocalizedStringResource("All", comment: "Saved tab: category chip for every saved place"),
                    isSelected: selectedCuisine == nil
                ) {
                    selectedCuisine = nil
                }
                ForEach(cuisines, id: \.self) { cuisine in
                    ChipButton(
                        title: LocalizedStringResource(stringLiteral: cuisine),
                        isSelected: selectedCuisine == cuisine
                    ) {
                        selectedCuisine = cuisine
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}

#Preview {
    @Previewable @State var cuisine: String?
    SavedCategoryChips(cuisines: ["Portuguese", "Japanese", "Pizza"], selectedCuisine: $cuisine)
        .padding()
}
