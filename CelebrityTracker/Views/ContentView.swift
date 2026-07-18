//
//  ContentView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 4/7/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var celebrityStore = CelebrityStore()

    var body: some View {
        TabView {
            FeedView().tabItem {
                Label("Feed", systemImage: "newspaper.fill")
            }

            FollowingView().tabItem {
                Label("Following", systemImage: "person.2.fill")
            }

            SettingsView().tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .environmentObject(celebrityStore)
    }
}

#Preview {
    ContentView()
}
