//
//  ContentView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 4/7/2026.
//

import SwiftUI

struct FeedPost: Identifiable {
    let id = UUID()
    let celebrity: String
    let handle: String
    let platform: String
    let message: String
    let initial: String
}

struct ContentView: View {

    let posts = [
        FeedPost(
            celebrity: "Taylor Swift",
            handle: "@taylorswift",
            platform: "Instagram",
            message: "New music, new memories. Thank you for being here.",
            initial: "T"
        ),
        FeedPost(
            celebrity: "Energy",
            handle: "@energy",
            platform: "Facebook",
            message: "New album released!!",
            initial: "E"
        ),
        FeedPost(
            celebrity: "Tom Hanks",
            handle: "@tomhanks",
            platform: "Instagram",
            message: "Toy Story 5, here I come",
            initial: "T"
        ),
    ]
    var body: some View{
        NavigationStack{
            List{
                ForEach(posts) {post in
                    FeedRow(post: post)
                }
            }
            .navigationTitle("Feed")
        }
    }
}


struct FeedRow: View {
    let post: FeedPost

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(.purple)
                .frame(width: 48, height: 48)
                .overlay {
                    Text(post.initial)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
            VStack(alignment: .leading, spacing: 4){
                Text(post.celebrity)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("\(post.handle) • \(post.platform)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(post.message)
                    .font(.subheadline)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    ContentView()
}
