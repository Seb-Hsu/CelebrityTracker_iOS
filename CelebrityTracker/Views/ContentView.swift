//
//  ContentView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 4/7/2026.
//

import Combine
import Foundation
import SwiftUI

struct FeedPost: Identifiable {
    let id = UUID()
    let celebrity: String
    let handle: String
    let platform: String
    let message: String
    let initial: String
    let date: Date

    var timeAgo: String {
        let seconds = Int(Date.now.timeIntervalSince(date))

        if seconds < 60 {
            return "Just now"
        } else if seconds < 3_600 {
            let minutes = seconds / 60
            return "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
        } else if seconds < 86_400 {
            let hours = seconds / 3_600
            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
        } else {
            let days = seconds / 86_400
            return "\(days) day\(days == 1 ? "" : "s") ago"
        }
    }
}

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

struct FeedView: View {

    let posts = [
        FeedPost(
            celebrity: "Taylor Swift",
            handle: "@taylorswift",
            platform: "Instagram",
            message: "New music, new memories. Thank you for being here.",
            initial: "T",
            date: .now.addingTimeInterval(-7_200)
        ),
        FeedPost(
            celebrity: "Energy",
            handle: "@energy",
            platform: "Facebook",
            message: "New album released!!",
            initial: "E",
            date: .now.addingTimeInterval(-3_600)
        ),
        FeedPost(
            celebrity: "Tom Hanks",
            handle: "@tomhanks",
            platform: "Instagram",
            message: "Toy Story 5, here I come",
            initial: "T",
            date: .now
        ),
    ]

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

                if visiblePosts.isEmpty {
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

struct Celebrity: Identifiable, Codable {
    let id = UUID()
    let name: String
    let handle: String
    let platform: String
    let initial: String
}

enum DuplicateCelebrity: Error {
    case celebrityAlreadyExists
}

final class CelebrityStore: ObservableObject {

    private let storageKey = "followedCelebrities"

    @Published var celebrities: [Celebrity] {
        didSet {
            save()
        }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
            let savedCelebrities = try? JSONDecoder().decode(
                [Celebrity].self,
                from: data
            )
        {
            celebrities = savedCelebrities
        } else {
            celebrities = [
                Celebrity(
                    name: "Taylor Swift",
                    handle: "@taylorswift",
                    platform: "Instagram",
                    initial: "T"
                ),
                Celebrity(
                    name: "Energy",
                    handle: "@energy",
                    platform: "Facebook",
                    initial: "E"
                ),
                Celebrity(
                    name: "Tom Hanks",
                    handle: "@tomhanks",
                    platform: "Instagram",
                    initial: "T"
                ),
            ]
        }
    }

    func addCelebrity(_ celebrity: Celebrity) throws {
        if celebrities.contains(where: {
            existingCelebrity in existingCelebrity.handle == celebrity.handle
        }) {
            throw DuplicateCelebrity.celebrityAlreadyExists
        }
        celebrities.append(celebrity)
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(celebrities) else {
            return

        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

struct FollowingView: View {

    @EnvironmentObject private var celebrityStore: CelebrityStore

    @State private var showingAddCelebrity = false

    @State private var searchText = ""

    var filteredCelebrities: [Celebrity] {
        if searchText.isEmpty {
            return celebrityStore.celebrities
        }

        return celebrityStore.celebrities.filter {
            celebrity in
            celebrity.name.localizedStandardContains(searchText)
                || celebrity.handle.localizedStandardContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredCelebrities) { celebrity in
                    NavigationLink {
                        CelebrityDetailView(celebrity: celebrity)
                    } label: {
                        HStack(spacing: 12) {
                            Circle().fill(.purple)
                                .frame(width: 48, height: 48)
                                .overlay {
                                    Text(celebrity.initial)
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(celebrity.name)
                                    .font(.headline)
                                Text(
                                    "\(celebrity.handle) • \(celebrity.platform)"
                                )
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete { offsets in
                    let idsToDelete = offsets.map {
                        filteredCelebrities[$0].id
                    }

                    celebrityStore.celebrities.removeAll {
                        celebrity in idsToDelete.contains(celebrity.id)
                    }
                }
            }
            .navigationTitle("Following")
            .searchable(
                text: $searchText,
                prompt: "Search celebrities or handles"
            )
            .toolbar {
                Button {
                    showingAddCelebrity = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddCelebrity) {
                AddCelebrityView()
            }
        }
    }
}

struct AddCelebrityView: View {
    @Environment(\.dismiss) private var dismiss

    @EnvironmentObject private var celebrityStore: CelebrityStore

    @State private var name = ""
    @State private var handle = ""
    @State private var platform = "Instagram"

    @State private var showingDuplicateError = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Celebrity") {
                    TextField("Name", text: $name)
                    TextField("Handle", text: $handle)
                }

                Section("Platform") {
                    Picker("Platform", selection: $platform) {
                        Text("Instagram").tag("Instagram")
                        Text("Facebook").tag("Facebook")
                    }
                }
            }
            .navigationTitle("Following celebrity")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let celebrity = Celebrity(
                            name: name,
                            handle: handle,
                            platform: platform,
                            initial: String(name.prefix(1)).uppercased()
                        )

                        do {
                            try celebrityStore.addCelebrity(celebrity)
                            dismiss()
                        } catch {
                            showingDuplicateError = true
                        }

                    }
                    .disabled(name.isEmpty || handle.isEmpty)
                }
            }
        }
        .alert("Duplicate Celebrity", isPresented: $showingDuplicateError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This celebrity handle is already in your follwoing list.")
        }
    }
}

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

            Label(
                celebrity.platform,
                systemImage: celebrity.platform == "Instagram"
                    ? "camera" : "person.2.fill"
            )
            .foregroundStyle(celebrity.platform == "Instagram" ? .pink : .blue)
            Spacer()
        }
        .padding()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SettingsView: View {
    @AppStorage("notificationsEnabled")
    private var notificationsEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Notifications") {
                    Toggle("New post alerts", isOn: $notificationsEnabled)
                }

                Section("About") {
                    LabeledContent("App", value: "CelebrityTracker")
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    ContentView()
}
