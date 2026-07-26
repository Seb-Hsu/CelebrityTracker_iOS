//
//  FeedView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import SwiftUI

struct FeedView: View {

//    let posts = [
//        FeedPost(
//            celebrity: "Taylor Swift",
//            handle: "@taylorswift",
//            platform: "Instagram",
//            message: "New music, new memories. Thank you for being here.",
//            initial: "T",
//            date: .now.addingTimeInterval(-7_200)
//        ),
//        FeedPost(
//            celebrity: "Energy",
//            handle: "@energy",
//            platform: "Facebook",
//            message: "New album released!!",
//            initial: "E",
//            date: .now.addingTimeInterval(-3_600)
//        ),
//        FeedPost(
//            celebrity: "Tom Hanks",
//            handle: "@tomhanks",
//            platform: "Instagram",
//            message: "Toy Story 5, here I come",
//            initial: "T",
//            date: .now
//        ),
//    ]
    @State private var posts: [FeedPost] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private let feedService = FeedService()

    @State private var selectedPlatform = "All"
    @EnvironmentObject private var celebrityStore: CelebrityStore

    let platforms = ["All", "Instagram", "Facebook"]

    var filteredPosts: [FeedPost] {
        if selectedPlatform == "All" {
            return posts
        } else {
            return posts.filter {
                post in post.platform == selectedPlatform
            }
        }
    }

    var visiblePosts: [FeedPost] {
        filteredPosts.filter {
            post in
            celebrityStore.celebrities.contains {
                celebrity in celebrity.handle == post.handle
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Platform", selection: $selectedPlatform) {
                    ForEach(platforms, id: \.self) { platform in Text(platform)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                if isLoading {
                    ProgressView("Loading feed...")
                } else if let errorMessage {
                    ContentUnavailableView("Could not load Feed", systemImage: "wifi.slash", description: Text(errorMessage))
                }else if visiblePosts.isEmpty {
                    ContentUnavailableView(
                        "No Updates",
                        systemImage: "bell.slash",
                        description: Text(
                            "Follow celebrities to see their updates here."
                        )
                    )
                } else {
                    List {
                        ForEach(visiblePosts) {
                            post in
                            NavigationLink {
                                FeedDetailView(post: post)
                            } label: {
                                FeedRow(post: post)
                            }
                        }
                    }
                }

            }
            .navigationTitle("Feed")
            .task {
                await loadFeed()
            }
        }
    }
    
    private func loadFeed() async {
        isLoading = true
        errorMessage = nil
        do{
            let remotePosts = try await feedService.fetchFeed(for: celebrityStore.celebrities)
            posts = remotePosts.map{FeedPost(remote: $0)}
        }catch{
            errorMessage = "Something went wrong. Pull to refresh to try again."
        }
        isLoading = false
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
            VStack(alignment: .leading, spacing: 4) {
                Text(post.celebrity)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("\(post.handle) • \(post.platform)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(post.timeAgo)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(post.message)
                    .font(.subheadline)
            }
        }
        .padding(.vertical, 6)
    }
}

struct FeedDetailView: View {
    let post: FeedPost

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Circle()
                    .fill(.purple)
                    .frame(width: 56, height: 56)
                    .overlay {
                        Text(post.initial)
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                VStack(alignment: .leading) {
                    Text(post.celebrity)
                        .font(.headline)
                    Text("\(post.handle) • \(post.platform)")
                        .foregroundStyle(.secondary)
                }
            }

            Text(post.message)
                .font(.title3)

            Spacer()
        }
        .padding()
        .navigationTitle("Update")
        .navigationBarTitleDisplayMode(.inline)
    }
}
