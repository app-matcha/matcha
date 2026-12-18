//
//  DiscoverTopBar.swift
//  Matcha
//

import SwiftUI

/// Home's top bar: where you're eating.
struct DiscoverTopBar: View {
    /// Nil while the deck follows the user's location.
    let areaName: String?
    /// True while the full-bleed card runs under the bar: the area sits on a glass pill with light text.
    var onPhoto = false
    let onPickArea: () -> Void

    var body: some View {
        GlassEffectContainer {
            HStack {
                BarGroup(onPhoto: onPhoto) {
                    Button(action: onPickArea) {
                        AreaLabel(areaName: areaName)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(accessibilityLabel)
                    .accessibilityInputLabels([visibleLabel, accessibilityLabel])
                    .accessibilityHint(Text("Choose where you’re eating", comment: "Home: area picker button hint"))
                }
                .accessibilityShowsLargeContentViewer()

                Spacer(minLength: 0)
            }
        }
        // NOTE: Bar content caps its text size like system bars; the large content viewer covers larger sizes.
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private var visibleLabel: Text {
        if let areaName {
            Text(verbatim: areaName)
        } else {
            Text("Near me", comment: "Home: top bar label while the deck follows the user's location")
        }
    }

    private var accessibilityLabel: Text {
        if let areaName {
            Text("Area: \(areaName)", comment: "Home: area picker button; the value is the area")
        } else {
            Text("Area: near me", comment: "Home: area picker button while the deck follows the user's location")
        }
    }

    private struct BarGroup<Content: View>: View {
        let onPhoto: Bool
        @ViewBuilder let content: Content

        var body: some View {
            if onPhoto {
                GlassPill { content.fixedSize(horizontal: false, vertical: true) }
            } else {
                content
            }
        }
    }

    private struct AreaLabel: View {
        let areaName: String?

        @Environment(\.isOnPhoto) private var isOnPhoto

        var body: some View {
            HStack(spacing: 6) {
                Image(systemName: areaName == nil ? "location.fill" : "mappin")
                    .foregroundStyle(iconColor)
                    .accessibilityHidden(true)
                Group {
                    if let areaName {
                        Text(verbatim: areaName)
                    } else {
                        Text("Near me", comment: "Home: top bar label while the deck follows the user's location")
                    }
                }
                .font(.matchaTitleSmall)
                .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2Text)
                .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.matchaCaption)
                    .foregroundStyle(isOnPhoto ? Color.v2On : Color.v2Text3)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }

        private var iconColor: Color {
            if isOnPhoto { .v2On } else if areaName == nil { .v2Sky } else { .v2Primary }
        }
    }
}

#Preview("On photo") {
    VStack {
        DiscoverTopBar(areaName: nil, onPhoto: true) {}
        DiscoverTopBar(areaName: "Santa Maria Maior e Misericórdia", onPhoto: true) {}
        Spacer()
    }
    .padding(.horizontal, 16)
    .background(Image(.photoPizza).resizable().scaledToFill().ignoresSafeArea())
}

#Preview("Near me") {
    VStack {
        DiscoverTopBar(areaName: nil) {}
        DiscoverTopBar(areaName: "Príncipe Real") {}
        DiscoverTopBar(areaName: "Santa Maria Maior e Misericórdia") {}
        Spacer()
    }
    .background(.v2Bg)
}

#Preview("Dark") {
    VStack {
        DiscoverTopBar(areaName: nil) {}
        Spacer()
    }
    .background(.v2Bg)
    .preferredColorScheme(.dark)
}
