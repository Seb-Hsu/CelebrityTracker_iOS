//
//  ContentView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 4/7/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                HStack(spacing: 12) {
                    Circle()
                        .fill(.purple)
                        .frame(width: 48, height: 48)
                        .overlay {
                            Text("T").font(.headline).foregroundStyle(.white)
                        }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Taylor Swift").font(.headline)
                        Text("@taylorswift · Instagram").font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(
                            "New music, new memories. Thank you for being here."
                        ).font(.subheadline)
                    }
                }
                .padding(.vertical, 6)
            }
            .navigationTitle("Feed")
        }
    }
}

#Preview {
    ContentView()
}
