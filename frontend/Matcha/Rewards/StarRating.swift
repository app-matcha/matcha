//
//  StarRating.swift
//  Matcha
//

import SwiftUI

struct StarRating: View {
    @Binding var rating: Int

    private let starCount = 5

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...starCount, id: \.self) { star in
                Button {
                    rating = star
                } label: {
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .resizable()
                        .scaledToFit()
                        .padding(2)
                        .foregroundStyle(star <= rating ? Color.v2Butter : Color.v2Line)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .sensoryFeedback(.selection, trigger: rating)
        .accessibilityRepresentation {
            Slider(
                value: Binding { Double(rating) } set: { rating = Int($0.rounded()) },
                in: 1...Double(starCount),
                step: 1
            ) {
                Text("Rating", comment: "Write a review: accessibility label of the star rating")
            }
            .accessibilityValue(Text("\(rating) of \(starCount) stars", comment: "Write a review: star rating value"))
        }
    }
}

#Preview("Light") {
    @Previewable @State var rating = 4
    StarRating(rating: $rating)
        .padding()
        .background(.v2Bg)
}

#Preview("Dark") {
    @Previewable @State var rating = 4
    StarRating(rating: $rating)
        .padding()
        .background(.v2Bg)
        .preferredColorScheme(.dark)
}
