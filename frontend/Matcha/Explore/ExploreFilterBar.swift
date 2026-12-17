//
//  ExploreFilterBar.swift
//  Matcha
//

import SwiftUI

struct ExploreFilterBar: View {
    @Binding var filter: ExploreFilter

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(ExploreFilter.allCases) { option in
                    ChipButton(title: option.title, isSelected: option == filter) {
                        filter = option
                    }
                }
            }
            .padding(.bottom, 4)
        }
        .contentMargins(.horizontal, .screenMargin, for: .scrollContent)
        .scrollIndicators(.hidden)
    }
}

#Preview("Light") {
    @Previewable @State var filter = ExploreFilter.all
    ExploreFilterBar(filter: $filter)
        .background(.v2Bg)
}
