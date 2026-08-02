//
//  FollowingView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import SwiftUI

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
            Group {
                if celebrityStore.celebrities.isEmpty {
                    ContentUnavailableView(
                        "No Celebrities Yet",
                        systemImage: "person.crop.circle.badge.plus",
                        description: Text(
                            "Tap + to start following celebrities."
                        )
                    )
                } else if filteredCelebrities.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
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
                                            "\(celebrity.handle)"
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
