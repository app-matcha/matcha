//
//  ContentView.swift
//  Matcha
//
//  Created by João Miranda on 12/02/2026.
//

import SwiftUI

struct ContentView: View {
    @SceneStorage("selectedTab") private var selectedTab: MainTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house", value: .home) {
                HomeView()
            }
            Tab("Explore", systemImage: "map", value: .explore) {
                ExploreView()
            }
            Tab("Saved", systemImage: "heart", value: .saved) {
                SavedEatsView()
            }
            Tab("Profile", systemImage: "person.crop.circle", value: .profile) {
                ProfileView()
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
