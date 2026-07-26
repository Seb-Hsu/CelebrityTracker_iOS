//
//  FeedResponse.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 26/7/2026.
//

import Foundation

struct FeedResponse: Codable {
    let posts: [RemoteFeedPost]
}

struct RemoteFeedPost: Codable {
    let celebrity: String
    let handle: String
    let source: String
    let headline: String
    let summary: String
    let url: String
    let publishedAt: String
}
