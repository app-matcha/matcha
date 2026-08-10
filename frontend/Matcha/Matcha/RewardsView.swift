//
//  RewardsView.swift
//  Matcha
//
//  Wireframe: Rewards screen — layout, spacing, hierarchy only.
//

import SwiftUI

struct RewardsView: View {
    private let horizontalMargin: CGFloat = 20
    private let sectionSpacing: CGFloat = 24
    private let cardGap: CGFloat = 18

    var body: some View {
        GeometryReader { geo in
            let headerHeight = geo.size.height * 0.09
            let pointsCardHeight = geo.size.height * 0.28
            let pillHeight = geo.size.height * 0.05
            let badgeRowHeight = geo.size.height * 0.14
            let rewardCardHeight = geo.size.height * 0.14
            let bottomNavHeight = geo.size.height * 0.09

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // 1. Header Row
                        HStack {
                            Text("Rewards")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Spacer()
                            Text("250 pts")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .padding(.horizontal, 16)
                                .frame(height: pillHeight)
                                .background(Capsule().stroke(Color.primary.opacity(0.3), lineWidth: 1))
                        }
                        .frame(height: headerHeight)
                        .padding(.horizontal, horizontalMargin)
                        
                        // 2. Points Balance Card
                        VStack(spacing: 12) {
                            Text("1,240")
                                .font(.system(size: 42, weight: .bold))
                            Text("Points Balance")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            GeometryReader { barGeo in
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.primary.opacity(0.15))
                                    .overlay(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.primary.opacity(0.35))
                                            .frame(width: barGeo.size.width * 0.6)
                                    }
                            }
                            .frame(height: 10)
                            Text("600 pts to next reward")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(width: geo.size.width * 0.90)
                        .frame(height: pointsCardHeight)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.primary.opacity(0.06)))
                        .padding(.top, 8)
                        .padding(.horizontal, horizontalMargin)
                        
                        // 3. Badges Section
                        Text("Badges")
                            .font(.headline)
                            .padding(.horizontal, horizontalMargin)
                            .padding(.top, sectionSpacing)
                        
                    ScrollView (.horizontal) {
                        HStack(spacing: 20) {
                            ForEach(0..<10, id: \.self) { _ in
                                VStack(spacing: 8) {
                                    Circle()
                                        .fill(Color.primary.opacity(0.15))
                                        .frame(width: 48, height: 48)
                                        .overlay(Image(systemName: "star").font(.body))
                                    Text("Badge")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: badgeRowHeight)
                        .padding(.horizontal, horizontalMargin)
                        .padding(.top, 8)
                    }.scrollIndicators(.hidden)

                        // 4. Available Rewards Section
                        Text("Available Rewards")
                            .font(.headline)
                            .padding(.horizontal, horizontalMargin)
                            .padding(.top, sectionSpacing)

                        VStack(spacing: cardGap) {
                            ForEach(0..<4, id: \.self) { _ in
                                rewardTaskCard(height: rewardCardHeight, progress: 0.6)
                            }
                        }
                        .padding(.horizontal, horizontalMargin)
                        .padding(.top, 12)
                        .padding(.bottom, bottomNavHeight + 24)
                    }
                }
                .background(Color.primary.opacity(0.04))

                Spacer(minLength: 0)
            }
        }
        #if os(iOS)
        .navigationBarHidden(true)
        #endif
    }

    private func rewardTaskCard(height: CGFloat, progress: CGFloat) -> some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.primary.opacity(0.12))
                .frame(width: height * 0.85, height: height * 0.85)
                .overlay(Image(systemName: "gift").font(.title2))
            VStack(alignment: .leading, spacing: 8) {
                Text("Complete 5 reviews")
                    .font(.subheadline)
                    .fontWeight(.medium)
                GeometryReader { barGeo in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.primary.opacity(0.15))
                        .overlay(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.primary.opacity(0.4))
                                .frame(width: barGeo.size.width * progress)
                        }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text("+50")
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .frame(height: height)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).stroke(Color.primary.opacity(0.2), lineWidth: 1))
    }
}

#Preview {
    RewardsView()
}
