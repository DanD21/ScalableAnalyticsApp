//
//  PostCacheStoreTests.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

import SwiftData
import Testing
@testable import ScalableAnalyticsApp

struct PostCacheStoreTests {

    @Test func saveAndLoadPosts() throws {
        let store = try makeStore()
        let posts = [
            Post(userId: 1, id: 1, title: "One", body: "Body 1"),
            Post(userId: 1, id: 2, title: "Two", body: "Body 2")
        ]

        try store.savePosts(posts)
        let loaded = try store.loadPosts()

        #expect(loaded.count == 2)
        #expect(loaded.first?.title == "One")
    }

    @Test func saveMergesAndRemovesStale() throws {
        let store = try makeStore()
        try store.savePosts([
            Post(userId: 1, id: 1, title: "One", body: "Body"),
            Post(userId: 1, id: 2, title: "Two", body: "Body")
        ])

        try store.savePosts([
            Post(userId: 1, id: 1, title: "One Updated", body: "Body"),
            Post(userId: 1, id: 3, title: "Three", body: "Body")
        ])

        let loaded = try store.loadPosts()
        #expect(loaded.count == 2)
        #expect(loaded.contains(where: { $0.id == 1 && $0.title == "One Updated" }))
        #expect(loaded.contains(where: { $0.id == 3 }))
        #expect(!loaded.contains(where: { $0.id == 2 }))
    }

    @Test func likePersistedAcrossRefresh() throws {
        let store = try makeStore()
        let posts = [
            Post(userId: 1, id: 1, title: "One", body: "Body"),
            Post(userId: 1, id: 2, title: "Two", body: "Body")
        ]

        try store.savePosts(posts)
        try store.setPostLiked(postID: 2, isLiked: true)

        // Refresh with updated data
        try store.savePosts([
            Post(userId: 1, id: 1, title: "One Updated", body: "Body"),
            Post(userId: 1, id: 2, title: "Two Updated", body: "Body")
        ])

        #expect(store.isPostLiked(postID: 2) == true)
        #expect(store.isPostLiked(postID: 1) == false)
    }

    @Test func unlikeRemovesLike() throws {
        let store = try makeStore()
        try store.savePosts([Post(userId: 1, id: 1, title: "One", body: "Body")])

        try store.setPostLiked(postID: 1, isLiked: true)
        #expect(store.isPostLiked(postID: 1) == true)

        try store.setPostLiked(postID: 1, isLiked: false)
        #expect(store.isPostLiked(postID: 1) == false)
    }

    // MARK: - Helper

    private func makeStore() throws -> SwiftDataPostCacheStore {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: CachedPost.self, configurations: config)
        return SwiftDataPostCacheStore(modelContainer: container)
    }
}
