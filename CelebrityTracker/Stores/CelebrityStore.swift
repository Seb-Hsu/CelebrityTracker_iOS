//
//  CelebrityStore.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import Foundation
import Combine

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
            #if DEBUG
            celebrities = [
                Celebrity(
                    name: "Taylor Swift",
                    nativeName: "Taylor Swift",
                    handle: "@taylorswift",
//                    platform: "Instagram",
                    initial: "T"
                ),
                Celebrity(
                    name: "Energy",
                    nativeName: "Energy 男團",
                    handle: "@energy",
//                    platform: "Facebook",
                    initial: "E"
                ),
                Celebrity(
                    name: "Tom Hanks",
                    nativeName: "Tom Hanks",
                    handle: "@tomhanks",
//                    platform: "Instagram",
                    initial: "T"
                ),
            ]
            #else
            celebrities = []
            #endif
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(celebrities) else {
            return

        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }
    
    func addCelebrity(_ celebrity: Celebrity) throws {
        if celebrities.contains(where: {
            existingCelebrity in existingCelebrity.handle == celebrity.handle
        }) {
            throw DuplicateCelebrity.celebrityAlreadyExists
        }
        celebrities.append(celebrity)
    }
}

enum DuplicateCelebrity: Error {
    case celebrityAlreadyExists
}
