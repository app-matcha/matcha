//
//  PhotoViewer.swift
//  Matcha
//

import SwiftUI

struct PhotoViewer<Photo: View>: View {
    let count: Int
    let aspectRatio: CGFloat
    let title: (Int) -> Text?
    let subtitle: Text?
    @ViewBuilder let photo: (Int) -> Photo

    @State private var selection: Int
    @State private var isZoomed = false
    @Environment(\.dismiss) private var dismiss

    init(
        count: Int,
        startIndex: Int = 0,
        aspectRatio: CGFloat = 1,
        subtitle: Text? = nil,
        title: @escaping (Int) -> Text? = { _ in nil },
        @ViewBuilder photo: @escaping (Int) -> Photo
    ) {
        self.count = count
        self.aspectRatio = aspectRatio
        self.subtitle = subtitle
        self.title = title
        self.photo = photo
        _selection = State(initialValue: startIndex)
    }

    var body: some View {
        NavigationStack {
            TabView(selection: $selection) {
                ForEach(0..<count, id: \.self) { index in
                    ZoomablePhoto(isZoomed: $isZoomed) {
                        Color.clear
                            .aspectRatio(aspectRatio, contentMode: .fit)
                            .overlay { photo(index) }
                            .clipped()
                    }
                    .accessibilityHidden(true)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            // NOTE: one adjustable element, because VoiceOver can't reliably page the TabView itself.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Photos", comment: "Photo viewer: VoiceOver label of the full-screen photos"))
            .accessibilityValue(position)
            .accessibilityAddTraits(.isImage)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: selection = min(selection + 1, count - 1)
                case .decrement: selection = max(selection - 1, 0)
                @unknown default: break
                }
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    title(selection)?
                        .font(.matchaTitle)
                        .foregroundStyle(.white)
                    subtitle?
                        .font(.matchaBody)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.horizontal, .screenMargin)
                .padding(.bottom, 48)
            }
            .background(.black)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(role: .close) { dismiss() }
                        .tint(.v2Text)
                }
                if count > 1 {
                    ToolbarItem(placement: .principal) {
                        Text("\(selection + 1) of \(count)", comment: "Photo viewer: the photo's position, e.g. 2 of 5")
                            .font(.matchaBodyStrong)
                            .foregroundStyle(.white)
                            .monospacedDigit()
                            .accessibilityHidden(true)
                    }
                }
            }
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        }
        .interactiveDismissDisabled(isZoomed)
        .environment(\.colorScheme, .dark)
    }

    private var position: Text {
        if let title = title(selection) {
            Text(
                "\(title), \(selection + 1) of \(count)",
                comment: "Photo viewer: VoiceOver value; the photo's name, then its position, e.g. Bacalhau, 2 of 5"
            )
        } else {
            Text(
                "\(selection + 1) of \(count)",
                comment: "Photo viewer: the photo's position, e.g. 2 of 5"
            )
        }
    }
}

#Preview {
    PhotoViewer(count: 3, subtitle: Text(verbatim: "Solar dos Presuntos")) { index in
        Text(verbatim: "Dish \(index + 1)")
    } photo: { _ in
        Color.orange
    }
}
