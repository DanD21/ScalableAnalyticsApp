//
//  PostsViewModel.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class PostsViewModel {

    // MARK: - State & Action

    struct State {
        var posts: [Post] = []
        var likedPostIDs: Set<Int> = []
        var isLoading = false
        var errorMessage: String?
        var selectedPost: Post?
        var isShowingCachedBadge = false
        fileprivate var hasLoaded = false
    }

    enum Action {
        case onAppear
        case refresh
        case postTapped(Post)
        case detailDismissed
    }

    // MARK: - Properties

    private(set) var state = State()

    private let repository: PostsRepository
    private let analyticsService: AnalyticsService
    private let postCacheStore: PostCacheStore
    private var loadingTask: Task<Void, Never>?

    // MARK: - Init

    init(repository: PostsRepository, analyticsService: AnalyticsService, postCacheStore: PostCacheStore) {
        self.repository = repository
        self.analyticsService = analyticsService
        self.postCacheStore = postCacheStore
    }

    // MARK: - Send

    func send(_ action: Action) {
        switch action {
        case .onAppear:
            guard !state.hasLoaded else { return }
            state.hasLoaded = true
            loadPosts(forceRefresh: false)

        case .refresh:
            loadPosts(forceRefresh: true)

        case .postTapped(let post):
            analyticsService.log(.postSelected(postID: post.id, postTitle: post.title))
            state.selectedPost = post

        case .detailDismissed:
            state.selectedPost = nil
            refreshLikedStatus()
        }
    }

    // MARK: - Private

    private func loadPosts(forceRefresh: Bool) {
        loadingTask?.cancel()

        state.isLoading = true
        state.errorMessage = nil

        loadingTask = Task {
            do {
                let result = try await repository.fetchPosts(forceRefresh: forceRefresh)
                guard !Task.isCancelled else { return }

                state.posts = result.posts
                state.isShowingCachedBadge = result.source == .cache
                state.isLoading = false
                refreshLikedStatus()

                // Stale-while-revalidate: if we got cached data, silently refresh from network
                if result.source == .cache && !forceRefresh {
                    await revalidate()
                }
            } catch is CancellationError {
                // Another load replaced this one — do nothing
            } catch {
                guard !Task.isCancelled else { return }
                state.errorMessage = error.localizedDescription
                state.isShowingCachedBadge = false
                state.isLoading = false
            }
        }
    }

    private func revalidate() async {
        do {
            let fresh = try await repository.fetchPosts(forceRefresh: true)
            guard !Task.isCancelled else { return }
            state.posts = fresh.posts
            state.isShowingCachedBadge = false
            refreshLikedStatus()
        } catch {
            // Silently keep cached data — user already has content
        }
    }

    private func refreshLikedStatus() {
        state.likedPostIDs = Set(state.posts.map(\.id).filter { postCacheStore.isPostLiked(postID: $0) })
    }
}
