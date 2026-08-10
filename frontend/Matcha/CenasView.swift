//
//  ContentView.swift
//  Matcha
//
//  Created by João Miranda on 13/02/2026.
//

import SwiftUI
internal import Combine

class GameSettings: ObservableObject {
    @Published var score = 0
}

struct ScoreView: View {
    
    @EnvironmentObject var settings: GameSettings
    
    var body: some View {
        Text("Score: \(settings.score)")
    }
    
}

struct CenasView: View {
    
    /// Just like ``StateObject`` and ``ObservableObject``, all classes used with ``EnvironmentObject`` must conform with the ObservableObject protocol
    @StateObject var settings = GameSettings()
    
    var body: some View {
        NavigationStack {
            VStack {
                Button("Increase Score") {
                    settings.score += 1
                }
                
                NavigationLink {
                    ScoreView()
                } label: {
                    Text("Show Detail View")
                }
            }.frame(height: 200)
            /// Adding an object to a view's environment makes the object available to
            /// subviews in the view's hierarchy. To retrieve the object in a subview,
            /// use the ``EnvironmentObject`` property wrapper.
        }.environmentObject(settings)
    }
}

#Preview {
    CenasView()
}
