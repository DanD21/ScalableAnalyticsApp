//
//  MockPostCacheStore.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

import Foundation
@testable import ScalableAnalyticsApp

enum MockCacheStoreError: Error {
    case simulatedFailure
}

final class MockPostCacheStore: PostCacheStore {
    var storedPosts: [Post] = []
    var likedPostIDs: Set<Int>
    var shouldThrowOnSetLiked = false

    init(likedPostIDs: Set<Int> = []) {
        self.likedPostIDs = likedPostIDs
    }

    func loadPosts() throws -> [Post] {
        storedPosts
    }

    func savePosts(_ posts: [Post]) throws {
        storedPosts = posts
    }

    func isPostLiked(postID: Int) -> Bool {
        likedPostIDs.contains(postID)
    }

    func setPostLiked(postID: Int, isLiked: Bool) throws {
        if shouldThrowOnSetLiked { throw MockCacheStoreError.simulatedFailure }
        if isLiked {
            likedPostIDs.insert(postID)
        } else {
            likedPostIDs.remove(postID)
        }
    }
}
