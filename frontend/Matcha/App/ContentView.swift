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
                    .tint(.v2Text)
            }
            Tab("Explore", systemImage: "map", value: .explore) {
                ExploreView()
                    .tint(.v2Text)
            }
            Tab("Saved", systemImage: "heart", value: .saved) {
                SavedEatsView()
                    .tint(.v2Text)
            }
            Tab("Profile", systemImage: "person.crop.circle", value: .profile) {
                ProfileView()
                    .tint(.v2Text)
            }
        }
        // NOTE: strawberry marks only the selected tab. Inside each tab the tint is the text colour, so back
        // buttons, toolbar items and other system controls stay monochrome, as Liquid Glass expects.
        .tint(.v2Primary)
        .environment(\.selectedTab, $selectedTab)
    }
}

#Preview {
    ContentView()
        .environment(SavedStore())
        .environment(AccountStore())
}
