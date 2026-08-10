//
//  ProfileView.swift
//  Matcha
//
//  Wireframe: Profile screen — layout, spacing, hierarchy only.
//

import SwiftUI

struct ProfileView: View {
    private let horizontalMargin: CGFloat = 20
    private let sectionSpacing: CGFloat = 28
    private let verticalRhythm: CGFloat = 18

    var body: some View {
        GeometryReader { geo in
            let headerHeight = geo.size.height * 0.09
            let avatarDiameter = geo.size.width * 0.20
            let profileCardHeight = geo.size.height * 0.38
            let listCardWidth = geo.size.width * 0.70
            let listCardHeight = geo.size.height * 0.24
            let reviewCardHeight = geo.size.height * 0.14
            let bottomNavHeight = geo.size.height * 0.09

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        // Main container (rounded top corners)
                        VStack(spacing: 0) {
                            // 1. Header Row
                            HStack {
                                Text("My Profile")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                Spacer()
                                Button {} label: {
                                    Image(systemName: "gearshape")
                                        .font(.title2)
                                        .frame(width: 44, height: 44)
                                        .background(Circle().stroke(Color.primary.opacity(0.3), lineWidth: 1))
                                }
                                .foregroundStyle(.primary)
                            }
                            .frame(height: headerHeight)
                            .padding(.horizontal, horizontalMargin)

                            // 2. Profile Card
                            VStack(spacing: verticalRhythm) {
                                ZStack(alignment: .bottomTrailing) {
                                    Circle()
                                        .fill(Color.primary.opacity(0.15))
                                        .frame(width: avatarDiameter, height: avatarDiameter)
                                    Image(systemName: "person.fill")
                                        .font(.system(size: avatarDiameter * 0.45))
                                        .foregroundStyle(.primary.opacity(0.5))
                                    Circle()
                                        .fill(Color.primary.opacity(0.2))
                                        .frame(width: 24, height: 24)
                                        .overlay(Image(systemName: "pencil").font(.caption2))
                                        .offset(x: 4, y: 4)
                                }

                                Text("Jane Doe")
                                    .font(.title)
                                    .fontWeight(.bold)
                                Text("Foodie Level")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                Rectangle()
                                    .fill(Color.primary.opacity(0.2))
                                    .frame(height: 1)
                                    .padding(.horizontal, horizontalMargin)

                                HStack(spacing: 0) {
                                    statColumn(value: "12", label: "Lists")
                                    statColumn(value: "48", label: "Reviews")
                                    statColumn(value: "5", label: "Badges")
                                }
                            }
                            .frame(width: geo.size.width * 0.90, height: profileCardHeight)
                            .padding(.vertical, verticalRhythm)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.primary.opacity(0.06)))
                            .padding(.top, 8)

                            // 3. My Lists section header
                            HStack {
                                Text("My Lists")
                                    .font(.headline)
                                Spacer()
                                Button("See All") {}
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(height: geo.size.height * 0.07)
                            .padding(.horizontal, horizontalMargin)
                            .padding(.top, sectionSpacing)

                            // 4. Horizontal list cards
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(0..<3, id: \.self) { _ in
                                        listCard(width: listCardWidth, height: listCardHeight)
                                    }
                                }
                                .padding(.horizontal, horizontalMargin)
                            }
                            .padding(.top, 8)

                            // 5. Recent Reviews section
                            HStack {
                                Text("Recent Reviews")
                                    .font(.headline)
                                Spacer()
                            }
                            .padding(.horizontal, horizontalMargin)
                            .padding(.top, sectionSpacing)

                            VStack(spacing: 12) {
                                ForEach(0..<3, id: \.self) { _ in
                                    recentReviewCard(height: reviewCardHeight)
                                }
                            }
                            .padding(.horizontal, horizontalMargin)
                            .padding(.top, 8)
                            .padding(.bottom, bottomNavHeight + 24)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.primary.opacity(0.04))
                                .ignoresSafeArea(edges: .bottom)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
                .background(Color.primary.opacity(0.06))

                Spacer(minLength: 0)
            }
        }
        #if os(iOS)
        .navigationBarHidden(true)
        #endif
    }

    private func statColumn(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.semibold)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func listCard(width: CGFloat, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.primary.opacity(0.12))
                .frame(height: height * 0.65)
            Text("List Title")
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.top, 8)
            Text("5 restaurants")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(width: width, height: height)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).stroke(Color.primary.opacity(0.2), lineWidth: 1))
    }

    private func recentReviewCard(height: CGFloat) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.primary.opacity(0.12))
                .frame(width: height * 0.9, height: height * 0.9)
            VStack(alignment: .leading, spacing: 4) {
                Text("Restaurant Name")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text("Short description of the visit or dish, two lines max.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Text("2 days ago")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text("4.5")
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .frame(height: height)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).stroke(Color.primary.opacity(0.2), lineWidth: 1))
    }
}

#Preview {
    ProfileView()
}
