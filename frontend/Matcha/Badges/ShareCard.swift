//
//  ShareCard.swift
//  Matcha
//

import SwiftUI

/// The image shared when a badge is earned. It carries everything, since most apps drop the message text.
struct ShareCard: View {
    let progress: ListProgress

    var body: some View {
        VStack(spacing: 0) {
            Text(verbatim: "matcha")
                .font(.matchaHeadline)
                .foregroundStyle(.white)
                .padding(.top, .space600)
            Spacer(minLength: 12)
            BadgeCoin(badge: progress.list.badge)
                .frame(width: 112, height: 112)
                .shadow(color: .black.opacity(0.22), radius: 10, y: 6)
            Text("I finished", comment: "Share card: small line above the list's title")
                .font(.matchaKicker)
                .tracking(2)
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.top, .space400)
            Text(verbatim: progress.list.title)
                .font(.matchaTitle)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .shadow(color: .v2PrimaryLip.opacity(0.5), radius: 0, y: 3)
                .padding(.horizontal, .space500)
                .padding(.top, .space100)
            VStack(spacing: .space150) {
                ForEach(progress.list.places) { place in
                    row(place)
                }
            }
            .padding(.horizontal, .space500)
            .padding(.top, .space400)
            Spacer(minLength: 12)
            Text(footer)
                .font(.matchaLabelSmall)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.bottom, .space500)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .background(
            LinearGradient(
                colors: [.v2Primary, .shareCardCoral, .v2Butter],
                startPoint: UnitPoint(x: 0.37, y: 0),
                endPoint: UnitPoint(x: 0.63, y: 1)
            ),
            in: .rect(cornerRadius: .radius600)
        )
        .dynamicTypeSize(.large)
        .environment(\.colorScheme, .light)
    }

    private var footer: String {
        let month = (progress.earnedAt ?? .now).formatted(.dateTime.month(.wide).year())
        return String(
            localized: "\(month) · \(progress.visitedCount) of \(progress.total)",
            comment: "Share card: footer; the values are the month earned and the places visited out of the total"
        )
    }

    static let size = CGSize(width: 300, height: 533)

    private func row(_ place: ListPlace) -> some View {
        HStack(spacing: .space200) {
            if let url = place.photos.first {
                RemotePhoto(url: url, size: .small)
                    .frame(width: 30, height: 30)
                    .clipShape(.circle)
                    .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
            }
            Text(verbatim: place.name)
                .font(.matchaLabelSmall)
                .foregroundStyle(.white)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, .space200)
        .frame(height: 40)
        .background(.white.opacity(0.2), in: .rect(cornerRadius: .radius300))
    }
}

#if DEBUG
    #Preview("All") {
        ScrollView {
            LazyVGrid(columns: [GridItem(), GridItem()]) {
                ForEach(SampleData.lists) { list in
                    ShareCard(progress: ListProgress(list: list, visits: [:]))
                        .scaleEffect(0.5)
                        .frame(width: 150, height: 267)
                }
            }
        }
    }
#endif
