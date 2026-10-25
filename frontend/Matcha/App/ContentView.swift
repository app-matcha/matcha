//
//  ContentView.swift
//  Matcha
//
//  Created by João Miranda on 12/02/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: MainTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(value: .home) {
                HomeView()
            } label: {
                Label("Home", systemImage: selectedTab == .home ? "house.fill" : "house")
                    .environment(\.symbolVariants, .none)
            }
            Tab(value: .saved) {
                SavedEatsView()
            } label: {
                Label("Saved", systemImage: selectedTab == .saved ? "heart.fill" : "heart")
                    .environment(\.symbolVariants, .none)
            }
            Tab(value: .rewards) {
                RewardsView()
            } label: {
                Label("Rewards", systemImage: selectedTab == .rewards ? "trophy.fill" : "trophy")
                    .environment(\.symbolVariants, .none)
            }
            Tab(value: .profile) {
                ProfileView()
            } label: {
                Label(
                    "Profile",
                    systemImage: selectedTab == .profile ? "person.crop.circle.fill" : "person.crop.circle"
                )
                    .environment(\.symbolVariants, .none)
            }
        }
        .tint(.v2Primary)
        .environment(\.selectedTab, $selectedTab)
    }
}

#Preview {
    ContentView()
        .environment(SavedStore())
        .environment(AccountStore())
}
