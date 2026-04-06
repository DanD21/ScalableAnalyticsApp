//
//  PostsRepository.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation

// MARK: - Data Source

enum PostsDataSource: Sendable {
    case network
    case cache
}

struct PostsFetchResult: Sendable {
    let posts: [Post]
    let source: PostsDataSource
}

// MARK: - Protocol

nonisolated protocol PostsRepository {
    func fetchPosts(forceRefresh: Bool) async throws -> PostsFetchResult
}

// MARK: - Implementation

nonisolated final class RemotePostsRepository: PostsRepository {
    private let apiClient: APIClient
    private let cacheStore: PostCacheStore

    init(apiClient: APIClient, cacheStore: PostCacheStore) {
        self.apiClient = apiClient
        self.cacheStore = cacheStore
    }

    func fetchPosts(forceRefresh: Bool) async throws -> PostsFetchResult {
        if !forceRefresh {
            let cached = try cacheStore.loadPosts()
            if !cached.isEmpty {
                return PostsFetchResult(posts: cached, source: .cache)
            }
        }

        do {
            let posts = try await apiClient.fetchPosts()
            try cacheStore.savePosts(posts)
            return PostsFetchResult(posts: posts, source: .network)
        } catch {
            let cached = (try? cacheStore.loadPosts()) ?? []
            if !cached.isEmpty {
                return PostsFetchResult(posts: cached, source: .cache)
            }
            throw error
        }
    }
}
