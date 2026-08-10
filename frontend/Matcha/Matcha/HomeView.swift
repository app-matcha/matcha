//
//  HomeView.swift
//  Matcha
//
//  Wireframe: Home screen — single featured card, floating actions, no scroll.
//

import SwiftUI

struct HomeView: View {
    private let horizontalMargin: CGFloat = 18
    private let titleTopMargin: CGFloat = 20
    private let tagSpacing: CGFloat = 10
    private let tagHeightRatio: CGFloat = 0.045  // ~4–5% of screen

    var body: some View {
        GeometryReader { geo in
            let headerHeight = geo.size.height * 0.10
            let pillHeight = geo.size.height * 0.055
            let cardWidth = geo.size.width * 0.91
            let cardHeight = geo.size.height * 0.67
            let imageAreaRatio: CGFloat = 0.58  // 55–60% of card
            let buttonDiameter = geo.size.width * 0.13   // 12–14%
            let buttonGap = geo.size.width * 0.07         // 6–8%
            let bottomNavHeight = geo.size.height * 0.09

            ZStack(alignment: .bottom) {
                // 1. Main container (rounded top corners)
                VStack(spacing: 0) {
                    // Top Header Row
                    HStack {
                        locationPill(height: pillHeight, width: geo.size.width * 0.40)
                        Spacer()
                        pointsPill(height: pillHeight, points: "1,250")
                    }
                    .frame(height: headerHeight)
                    .padding(.horizontal, horizontalMargin)

                    // 2. Featured Restaurant Card
                    VStack(alignment: .leading, spacing: 0) {
                        // A. Image area (55–60% of card)
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.primary.opacity(0.12))
                            .frame(height: cardHeight * imageAreaRatio)
                            .overlay(Image(systemName: "photo").font(.largeTitle).foregroundStyle(.primary.opacity(0.3)))

                        // B. Title
                        Text("Featured Restaurant")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.top, titleTopMargin)
                            .padding(.horizontal, 4)

                        // C. Category tags row
                        HStack(spacing: tagSpacing) {
                            tagChip("Italian", height: geo.size.height * tagHeightRatio)
                            tagChip("Pasta", height: geo.size.height * tagHeightRatio)
                            tagChip("$$", height: geo.size.height * tagHeightRatio)
                        }
                        .padding(.top, 12)

                        // D. Info row (distance + rating | status)
                        HStack(alignment: .center) {
                            HStack(spacing: 16) {
                                HStack(spacing: 6) {
                                    Image(systemName: "location")
                                        .font(.caption)
                                    Text("0.8 km")
                                        .font(.subheadline)
                                }
                                HStack(spacing: 6) {
                                    Image(systemName: "star.fill")
                                        .font(.caption)
                                    Text("4.5")
                                        .font(.subheadline)
                                }
                            }
                            Spacer()
                            Text("Open Now")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 14)
                        .padding(.bottom, 20)
                    }
                    .frame(width: cardWidth, height: cardHeight)
                    .padding(.horizontal, (geo.size.width - cardWidth) / 2)
                    .background(RoundedRectangle(cornerRadius: 20).fill(Color.primary.opacity(0.06)))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.primary.opacity(0.15), lineWidth: 1))
                    .padding(.top, 8)

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // 3. Floating action buttons (overlay, above card)
                HStack(spacing: buttonGap) {
                    floatingButton(icon: "xmark", diameter: buttonDiameter)
                    floatingButton(icon: "star", diameter: buttonDiameter)
                    floatingButton(icon: "heart", diameter: buttonDiameter)
                }
                .padding(.bottom, bottomNavHeight + 24)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        #if os(iOS)
        .navigationBarHidden(true)
        #endif
    }

    private func locationPill(height: CGFloat, width: CGFloat) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "location")
                .font(.subheadline)
            Text("San Francisco")
                .font(.subheadline)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .frame(maxWidth: width, alignment: .leading)
        .padding(.horizontal, 14)
        .background(Capsule().stroke(Color.primary.opacity(0.3), lineWidth: 1))
    }

    private func pointsPill(height: CGFloat, points: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "star")
                .font(.subheadline)
            Text(points)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 16)
        .frame(height: height)
        .background(Capsule().stroke(Color.primary.opacity(0.3), lineWidth: 1))
    }

    private func tagChip(_ title: String, height: CGFloat) -> some View {
        Text(title)
            .font(.caption)
            .padding(.horizontal, 12)
            .frame(height: height)
            .background(Capsule().stroke(Color.primary.opacity(0.3), lineWidth: 1))
    }

    private func floatingButton(icon: String, diameter: CGFloat) -> some View {
        Button {} label: {
            Image(systemName: icon)
                .font(.system(size: diameter * 0.4, weight: .medium))
                .foregroundStyle(.primary)
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(Color.primary.opacity(0.08)))
                .overlay(Circle().stroke(Color.primary.opacity(0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
}
