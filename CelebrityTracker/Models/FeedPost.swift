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
//    let plaform: String
    let source: String
    let message: String
    let summary: String
    let articleURL: String
    let initial: String
    let date: Date

//    var timeAgo: String {
//        let seconds = Int(Date.now.timeIntervalSince(date))
//
//        if seconds < 60 {
//            return "Just now"
//        } else if seconds < 3_600 {
//            let minutes = seconds / 60
//            return "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
//        } else if seconds < 86_400 {
//            let hours = seconds / 3_600
//            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
//        } else {
//            let days = seconds / 86_400
//            return "\(days) day\(days == 1 ? "" : "s") ago"
//        }
//    }
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: .now)
    }
}

extension FeedPost {
    init(remote: RemoteFeedPost) {
        self.celebrity = remote.celebrity
        self.handle = remote.handle
        self.source = remote.source
        self.message = remote.headline
        self.summary = remote.summary
        self.articleURL = remote.url
        self.initial = String(remote.celebrity.prefix(1)).uppercased()
        self.date = ISO8601DateFormatter().date(from: remote.publishedAt) ?? .now
    }
}
