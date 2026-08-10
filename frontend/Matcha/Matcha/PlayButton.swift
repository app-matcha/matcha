//
//  PlayButton.swift
//  Matcha
//
//  Created by João Miranda on 13/02/2026.
//

import SwiftUI

struct PlayButton: View {
    
    @State private var isPlaying: Bool = false
    
    
    var body: some View {
        Button(isPlaying ? "Pause": "Play") {
            isPlaying.toggle()
        }
    }
}

#Preview {
    PlayButton()
}
