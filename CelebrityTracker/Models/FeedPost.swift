//
//  FeedPost.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import Foundation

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

extension FeedPost {
    init(remote: RemoteFeedPost) {
        self.celebrity = remote.celebrity
        self.handle = remote.handle
        self.platform = remote.source
        self.message = remote.headline
        self.initial = String(remote.celebrity.prefix(1)).uppercased()
        self.date = ISO8601DateFormatter().date(from: remote.publishedAt) ?? .now
    }
}
