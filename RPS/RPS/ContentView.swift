//
//  ContentView.swift
//  RPS
//
//  Created by Kenji Dodobara on 5/12/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Version 1 — Native Apple") {
                    Version1NativeView()
                }
                NavigationLink("Version 2 — Material 3") {
                    Version2MaterialView()
                }
                NavigationLink("Version 3 — Retro Arcade") {
                    Version3RetroArcadeView()
                }
                NavigationLink("Version 4 — Best of 5") {
                    Version4BestOfFiveView()
                }
            }
            .navigationTitle("RPS Versions")
        }
    }
}

#Preview {
    ContentView()
}
