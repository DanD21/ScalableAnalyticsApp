//
//  PostCacheStore.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation
import SwiftData

// MARK: - Protocol

nonisolated protocol PostCacheStore {
    func loadPosts() throws -> [Post]
    func savePosts(_ posts: [Post]) throws
    func isPostLiked(postID: Int) -> Bool
    func setPostLiked(postID: Int, isLiked: Bool) throws
}

// MARK: - SwiftData Implementation

nonisolated final class SwiftDataPostCacheStore: PostCacheStore {
    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func loadPosts() throws -> [Post] {
        let context = ModelContext(modelContainer)
        var descriptor = FetchDescriptor<CachedPost>()
        descriptor.sortBy = [SortDescriptor(\.id)]
        return try context.fetch(descriptor).map(\.asPost)
    }

    func savePosts(_ posts: [Post]) throws {
        let context = ModelContext(modelContainer)
        let existing = try context.fetch(FetchDescriptor<CachedPost>())
        var existingByID = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })

        for post in posts {
            if let cached = existingByID.removeValue(forKey: post.id) {
                cached.userID = post.userId
                cached.title = post.title
                cached.body = post.body
                cached.cachedAt = .now
            } else {
                context.insert(CachedPost(post: post))
            }
        }

        for stale in existingByID.values {
            context.delete(stale)
        }

        try context.save()
    }

    func isPostLiked(postID: Int) -> Bool {
        let context = ModelContext(modelContainer)
        var descriptor = FetchDescriptor<CachedPost>(
            predicate: #Predicate { $0.id == postID }
        )
        descriptor.fetchLimit = 1
        return (try? context.fetch(descriptor).first?.isLiked) ?? false
    }

    func setPostLiked(postID: Int, isLiked: Bool) throws {
        let context = ModelContext(modelContainer)
        var descriptor = FetchDescriptor<CachedPost>(
            predicate: #Predicate { $0.id == postID }
        )
        descriptor.fetchLimit = 1

        if let entity = try context.fetch(descriptor).first {
            entity.isLiked = isLiked
            try context.save()
        }
    }
}
