//
//  ShareCard.swift
//  Matcha
//

import SwiftUI

/// The image shared when a badge is earned. It carries everything, since most apps drop the message text.
struct ShareCard: View {
    static let size = CGSize(width: 300, height: 480)

    let progress: ListProgress

    var body: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 0)
            BadgeCoin(badge: progress.list.badge)
                .frame(width: 150, height: 150)
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            Text(verbatim: progress.list.title)
                .font(.matchaTitle)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .shadow(color: progress.list.badge.lip, radius: 0, y: 3)
                .padding(.horizontal, 20)
            HStack(spacing: -10) {
                ForEach(progress.list.places) { place in
                    if let photo = place.photos.first {
                        Image(photo)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 34, height: 34)
                            .clipShape(.circle)
                            .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                    }
                }
            }
            Text("All \(progress.total) places visited", comment: "Share card: line under the place photos")
                .font(.matchaLabel)
                .foregroundStyle(.white)
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                Image(systemName: "leaf.fill")
                    .font(.matchaCaption)
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(.v2Matcha, in: .rect(cornerRadius: 6))
                Text(verbatim: "Matcha")
                    .font(.matchaTitleSmall)
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding([.horizontal, .bottom], 20)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .background(
            LinearGradient(
                colors: [progress.list.badge.face, progress.list.badge.lip],
                startPoint: .top,
                endPoint: .bottom
            ),
            in: .rect(cornerRadius: 28)
        )
        .dynamicTypeSize(.large)
        .environment(\.colorScheme, .light)
    }
}

#Preview("All") {
    ScrollView {
        LazyVGrid(columns: [GridItem(), GridItem()]) {
            ForEach(SampleData.lists) { list in
                ShareCard(progress: ListProgress(list: list, visits: [:]))
                    .scaleEffect(0.5)
                    .frame(width: 150, height: 240)
            }
        }
    }
}
