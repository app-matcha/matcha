//
//  BadgeEarnedView.swift
//  Matcha
//

import SwiftUI

/// The moment a list is finished: the coin lands, the ring around it closes, and the places pop in around it.
struct BadgeEarnedView: View {
    let progress: ListProgress

    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasLanded = false
    @State private var ringProgress = 0.0
    @State private var shownPhotos = 0
    @State private var raysTurn = 0.0
    @State private var share: BadgeShare?
    @ScaledMetric(relativeTo: .largeTitle) private var ringSize = 210.0

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Label {
                        Text("Close", comment: "Badge earned: button that closes the screen")
                    } icon: {
                        Image(systemName: "xmark")
                    }
                    .labelStyle(.iconOnly)
                    .font(.matchaLabel)
                    .foregroundStyle(.v2Text2)
                    .frame(width: 36, height: 36)
                    .background(.v2Subtle, in: .circle)
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding(.horizontal, .screenMargin)

            Spacer(minLength: 0)

            ZStack {
                BadgeRays()
                    .rotationEffect(.degrees(raysTurn))
                    .frame(width: ringSize * 2.4, height: ringSize * 2.4)
                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(.v2Matcha, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: ringSize, height: ringSize)
                BadgeCoin(badge: progress.list.badge)
                    .frame(width: ringSize * 0.8, height: ringSize * 0.8)
                    .scaleEffect(hasLanded ? 1 : 0.3)
                    .opacity(hasLanded ? 1 : 0)
                ForEach(progress.list.places.enumerated(), id: \.element.id) { index, place in
                    placePhoto(place)
                        .offset(photoOffset(index))
                        .scaleEffect(index < shownPhotos ? 1 : 0.2)
                        .opacity(index < shownPhotos ? 1 : 0)
                }
            }
            .frame(height: ringSize * 1.6)
            .accessibilityElement()
            .accessibilityLabel(Text(
                "Badge earned: \(progress.list.title)",
                comment: "Badge earned: spoken description of the badge; the value is the list's title"
            ))

            Text("New badge", comment: "Badge earned: kicker above the list's name")
                .font(.matchaKicker)
                .textCase(.uppercase)
                .tracking(1.4)
                .foregroundStyle(.v2PrimaryText)
            StickerTitle(title: progress.list.title)
                .padding(.horizontal, 32)

            Spacer(minLength: 0)

            VStack(spacing: 12) {
                if let share {
                    ShareLink(
                        item: share.image,
                        message: Text(verbatim: share.message),
                        preview: SharePreview(share.title, image: share.image)
                    ) {
                        Text("Share", comment: "Badge earned: button that opens the share sheet with the badge card")
                    }
                    .buttonStyle(.matchaPrimary)
                }
                Button {
                    dismiss()
                } label: {
                    Text("Done", comment: "Badge earned: button that closes the screen")
                        .font(.matchaBodyStrong)
                        .foregroundStyle(.v2Text2)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, .screenMargin)
        }
        .padding(.vertical, 12)
        .background(.v2Bg)
        .sensoryFeedback(.success, trigger: ringProgress == 1)
        .task {
            share = BadgeShare(progress: progress, scale: displayScale)
            await play()
        }
    }

    private func placePhoto(_ place: ListPlace) -> some View {
        Group {
            if let photo = place.photos.first {
                Image(photo)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.v2Subtle
            }
        }
        .frame(width: 48, height: 48)
        .clipShape(.circle)
        .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
    }

    /// Places sit evenly around the ring, the first one at the top.
    private func photoOffset(_ index: Int) -> CGSize {
        let count = max(progress.list.places.count, 1)
        let angle = Double(index) / Double(count) * 2 * .pi - .pi / 2
        let radius = ringSize * 0.72
        return CGSize(width: cos(angle) * radius, height: sin(angle) * radius)
    }

    private func play() async {
        guard !reduceMotion else {
            hasLanded = true
            ringProgress = 1
            shownPhotos = progress.list.places.count
            return
        }
        withAnimation(.spring(duration: 0.5, bounce: 0.45)) { hasLanded = true }
        withAnimation(.linear(duration: 60).repeatForever(autoreverses: false)) { raysTurn = 360 }
        try? await Task.sleep(for: .milliseconds(350))
        withAnimation(.easeInOut(duration: 0.9)) { ringProgress = 1 }
        for index in progress.list.places.indices {
            try? await Task.sleep(for: .milliseconds(140))
            withAnimation(.spring(duration: 0.4, bounce: 0.5)) { shownPhotos = index + 1 }
        }
    }
}

#Preview("Light") {
    BadgeEarnedView(progress: ListProgress(list: SampleData.lists[0], visits: [:]))
}

#Preview("Dark") {
    BadgeEarnedView(progress: ListProgress(list: SampleData.lists[7], visits: [:]))
        .preferredColorScheme(.dark)
}

#Preview("AX3") {
    BadgeEarnedView(progress: ListProgress(list: SampleData.lists[5], visits: [:]))
        .dynamicTypeSize(.accessibility3)
}
