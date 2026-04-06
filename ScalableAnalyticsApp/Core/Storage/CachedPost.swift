//
//  CachedPost.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation
import SwiftData

@Model
final class CachedPost {
    @Attribute(.unique) var id: Int
    var userID: Int
    var title: String
    var body: String
    var isLiked: Bool
    var cachedAt: Date

    init(post: Post, isLiked: Bool = false, cachedAt: Date = .now) {
        self.id = post.id
        self.userID = post.userId
        self.title = post.title
        self.body = post.body
        self.isLiked = isLiked
        self.cachedAt = cachedAt
    }

    var asPost: Post {
        Post(userId: userID, id: id, title: title, body: body)
    }
}
