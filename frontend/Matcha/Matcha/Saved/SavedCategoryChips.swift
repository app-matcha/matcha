//
//  SavedCategoryChips.swift
//  Matcha
//

import SwiftUI

struct SavedCategoryChips: View {
    @Binding var selectedCategory: FoodCategory?

    var body: some View {
        ScrollView(.horizontal) {
            HStack {
                ChipButton(
                    title: LocalizedStringResource("All", comment: "Saved tab: category chip for every saved place"),
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                ForEach(FoodCategory.allCases) { category in
                    ChipButton(title: category.title, isSelected: selectedCategory == category) {
                        selectedCategory = category
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}

#Preview {
    @Previewable @State var category: FoodCategory?
    SavedCategoryChips(selectedCategory: $category)
        .padding()
}
