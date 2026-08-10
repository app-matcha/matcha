//
//  ContentView.swift
//  Matcha
//
//  Created by João Miranda on 12/02/2026.
//

import SwiftUI

enum MainTab: Int, CaseIterable {
    case home = 0
    case saved = 1
    case rewards = 2
    case profile = 3
}

struct ContentView: View {
    @State private var selectedTab: MainTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label(Constants.homeString, systemImage: Constants.houseIconString)
                }
                .tag(MainTab.home)
            SavedEatsView()
                .tabItem {
                    Label(Constants.savedString, systemImage: Constants.heartIconString)
                }
                .tag(MainTab.saved)
            RewardsView()
                .tabItem {
                    Label(Constants.RewardsString, systemImage: Constants.starIconString)
                }
                .tag(MainTab.rewards)
            ProfileView()
                .tabItem {
                    Label(Constants.profileString, systemImage: Constants.personIconString)
                }
                .tag(MainTab.profile)
        }
    }
}

#Preview {
    ContentView()
    
}
