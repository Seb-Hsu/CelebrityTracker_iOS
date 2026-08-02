//
//  Celebrity.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import Foundation

struct Celebrity: Identifiable, Codable {
    let id = UUID()
    let name: String
    let nativeName: String
    let handle: String
    //let platform: String
    let initial: String
}
