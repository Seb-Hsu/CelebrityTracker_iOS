//
//  Celebrity.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 4/7/2026.
//

import Foundation


struct Celebrity: Codable, Identifiable, Equatable{
    let id: UUID
    var name: String
    let account: String
}
