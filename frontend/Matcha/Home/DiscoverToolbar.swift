//
//  DiscoverToolbar.swift
//  Matcha
//

import SwiftUI

struct DiscoverToolbar: ToolbarContent {
    let areaName: String
    let cups: Int
    let leaves: Int
    let onPhoto: Bool
    let onPickArea: () -> Void

    var body: some ToolbarContent {
        // NOTE: One principal item spanning the bar; split leading and trailing items fold the stats into an
        // overflow menu, since the bar gives the trailing side less width than the pill needs.
        ToolbarItem(placement: .principal) {
            GlassEffectContainer {
                HStack {
                    BarGroup(onPhoto: onPhoto) {
                        Button(action: onPickArea) {
                            AreaLabel(areaName: areaName)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            Text("Area: \(areaName)", comment: "Home: area picker button; the value is the area")
                        )
                        .accessibilityHint(Text("Choose where you’re eating", comment: "Home: area picker button hint"))
                    }
                    .accessibilityShowsLargeContentViewer()

                    Spacer(minLength: 8)

                    BarGroup(onPhoto: onPhoto) {
                        HStack(spacing: 12) {
                            CupsLabel(cups: cups)
                            PointsPill(leaves: leaves)
                        }
                    }
                    .accessibilityShowsLargeContentViewer()
                }
            }
            .frame(maxWidth: .infinity)
            // NOTE: Bar content caps its text size like system bars; the large content viewer covers larger sizes.
            .dynamicTypeSize(...DynamicTypeSize.large)
        }
        .sharedBackgroundVisibility(.hidden)
    }

    private struct BarGroup<Content: View>: View {
        let onPhoto: Bool
        @ViewBuilder let content: Content

        var body: some View {
            if onPhoto {
                GlassPill { content.fixedSize() }
            } else {
                content.fixedSize()
            }
        }
    }

    private struct AreaLabel: View {
        let areaName: String

        @Environment(\.isOnPhoto) private var isOnPhoto

        var body: some View {
            HStack(spacing: 6) {
                Image(systemName: "mappin")
                    .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2Primary)
                Text(verbatim: areaName)
                    .font(.matchaTitleSmall)
                    .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2Text)
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.matchaCaption)
                    .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2Text3)
            }
        }
    }

    private struct CupsLabel: View {
        let cups: Int

        @Environment(\.isOnPhoto) private var isOnPhoto

        var body: some View {
            HStack(spacing: 4) {
                Image(systemName: "cup.and.saucer.fill")
                    .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2Matcha)
                Text(cups, format: .number)
                    .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2MatchaText)
            }
            .font(.matchaButton)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("\(cups) cups this month", comment: "Home: VoiceOver label for the cups count"))
        }
    }
}

#Preview("On photo") {
    NavigationStack {
        Image(.photoPizza)
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .toolbar {
                DiscoverToolbar(areaName: "Príncipe Real", cups: 4, leaves: 1250, onPhoto: true) {}
            }
    }
}

#Preview("Light") {
    NavigationStack {
        Color.v2Bg
            .ignoresSafeArea()
            .toolbar {
                DiscoverToolbar(areaName: "Príncipe Real", cups: 4, leaves: 1250, onPhoto: false) {}
            }
    }
}

#Preview("Dark") {
    NavigationStack {
        Color.v2Bg
            .ignoresSafeArea()
            .toolbar {
                DiscoverToolbar(areaName: "Príncipe Real", cups: 4, leaves: 1250, onPhoto: false) {}
            }
    }
    .preferredColorScheme(.dark)
}
