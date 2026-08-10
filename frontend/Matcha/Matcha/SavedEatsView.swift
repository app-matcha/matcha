//
//  SavedEatsView.swift
//  Matcha
//
//  Wireframe: Saved Eats screen — layout, spacing, hierarchy only.
//

import SwiftUI

struct SavedEatsView: View {
    private let horizontalMargin: CGFloat = 18
    private let sectionSpacing: CGFloat = 24
    private let filterChipSpacing: CGFloat = 10

    private let mockCategories = ["All", "Italian", "Fast Food", "Asian", "Desserts"]

    var body: some View {
        GeometryReader { geo in
            let headerHeight = geo.size.height * 0.09
            let searchBarHeight = geo.size.height * 0.065
            let filterHeight = geo.size.height * 0.055
            let cardHeight = geo.size.height * 0.30
            let pillHeight = geo.size.height * 0.05
            let bottomNavHeight = geo.size.height * 0.09

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // 1. Header Row
                        HStack {
                            Text("Saved Eats")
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

                        // 2. Search Bar
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(.secondary)
                            Text("Search saved restaurants")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                        .frame(height: searchBarHeight)
                        .padding(.horizontal, 16)
                        .background(RoundedRectangle(cornerRadius: 12).stroke(Color.primary.opacity(0.25), lineWidth: 1))
                        .padding(.horizontal, horizontalMargin)
                        .padding(.top, 8)

                        // 3. Category Filters
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: filterChipSpacing) {
                                ForEach(mockCategories, id: \.self) { title in
                                    Text(title)
                                        .font(.subheadline)
                                        .padding(.horizontal, 16)
                                        .frame(height: filterHeight)
                                        .background(Capsule().stroke(Color.primary.opacity(0.3), lineWidth: 1))
                                }
                            }
                            .padding(.horizontal, horizontalMargin)
                        }
                        .frame(height: filterHeight + 8)
                        .padding(.top, sectionSpacing)

                        // 4. Restaurant Cards
                        VStack(spacing: 20) {
                            ForEach(0..<4, id: \.self) { _ in
                                savedRestaurantCard(height: cardHeight, width: geo.size.width * 0.92)
                            }
                        }
                        .padding(.horizontal, horizontalMargin)
                        .padding(.top, sectionSpacing)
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

    private func savedRestaurantCard(height: CGFloat, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.primary.opacity(0.12))
                    .frame(height: height * 0.62)
                Image(systemName: "heart.fill")
                    .font(.title3)
                    .foregroundStyle(.primary.opacity(0.6))
                    .padding(12)
            }

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Restaurant Name")
                        .font(.headline)
                    Text("Italian • 0.8 km")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        ForEach(["Pasta", "Cozy"], id: \.self) { tag in
                            Text(tag)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.primary.opacity(0.1)))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text("4.5")
                    .font(.headline)
            }
            .padding(16)
        }
        .frame(width: width)
        .frame(height: height)
        .background(RoundedRectangle(cornerRadius: 16).stroke(Color.primary.opacity(0.2), lineWidth: 1))
    }
}

#Preview {
    SavedEatsView()
}
