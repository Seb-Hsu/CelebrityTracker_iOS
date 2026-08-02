//
//  CelebrityDetailView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import SwiftUI

struct CelebrityDetailView: View {
    let celebrity: Celebrity

    var body: some View {
        VStack(spacing: 16) {
            Circle()
                .fill(.purple)
                .frame(width: 96, height: 96)
                .overlay {
                    Text(celebrity.initial)
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                }

            Text(celebrity.name)
                .font(.title.bold())

            Text(celebrity.handle)
                .foregroundStyle(.secondary)

//            Label(
//                celebrity.platform,
//                systemImage: celebrity.platform == "Instagram"
//                    ? "camera" : "person.2.fill"
//            )
//            .foregroundStyle(celebrity.platform == "Instagram" ? .pink : .blue)
            Spacer()
        }
        .padding()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}
