//
//  FeedView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import SwiftUI

struct FeedView: View {

    @State private var posts: [FeedPost] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var hasLoadedOnce = false
    @State private var selectedCelebrity = "All"

    private let feedService = FeedService()

    @EnvironmentObject private var celebrityStore: CelebrityStore

    var filteredPosts: [FeedPost] {
        if selectedCelebrity == "All" {
            return posts
        } else {
            return posts.filter {
                post in post.celebrity == selectedCelebrity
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
                Picker("Celebrity", selection: $selectedCelebrity) {
                    Text("All").tag("All")
                    ForEach(celebrityStore.celebrities) { celebrity in
                        Text(celebrity.name).tag(celebrity.name)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if isLoading && !hasLoadedOnce {
                    ProgressView("Loading feed...")
                } else if let errorMessage, !hasLoadedOnce {
                    ContentUnavailableView(
                        "Could not load Feed",
                        systemImage: "wifi.slash",
                        description: Text(errorMessage)
                    )
                } else if visiblePosts.isEmpty {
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
                    .refreshable {
                        await loadFeed()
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
        do {
            let remotePosts = try await feedService.fetchFeed(
                for: celebrityStore.celebrities
            )
            posts = remotePosts.map { FeedPost(remote: $0) }
        } catch {
            //print("Feed fetch failed: \(error)")  //in case something goes wrong
            errorMessage = "Something went wrong. Pull to refresh to try again."
        }
        isLoading = false
        hasLoadedOnce = true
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
                Text("\(post.handle) • \(post.source)")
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
                    Text("\(post.handle) • \(post.source)")
                        .foregroundStyle(.secondary)
                }
            }

            Text(post.message)
                .font(.title3)

            Text(post.summary)
                .font(.body)
                .foregroundStyle(.secondary)

            if let url = URL(string: post.articleURL) {
                Link("Read full article", destination: url)
                    .font(.headline)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Update")
        .navigationBarTitleDisplayMode(.inline)
    }
}
