//
//  FeedService.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 26/7/2026.
//

import Foundation

enum FeedServiceError: Error {
    case invalidURL
    case invalidResponse
}

final class FeedService {
    private let baseURL = "https://celebrity-tracker-api.onrender.com"

    func fetchFeed(for celebrities: [Celebrity]) async throws
        -> [RemoteFeedPost]
    {
        var components = URLComponents(string: "\(baseURL)/api/feed")
        components?.queryItems = celebrities.map { celeb in
            URLQueryItem(
                name: "celebrity",
                value: "\(celeb.handle):\(celeb.nativeName)"
            )
        }

        guard let url = components?.url else {
            throw FeedServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
            httpResponse.statusCode == 200
        else {
            throw FeedServiceError.invalidResponse
        }

        let decoded = try JSONDecoder().decode(FeedResponse.self, from: data)
        return decoded.posts
    }
}
