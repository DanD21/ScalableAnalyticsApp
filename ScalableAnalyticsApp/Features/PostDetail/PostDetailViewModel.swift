//
//  PostDetailViewModel.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class PostDetailViewModel {

    // MARK: - State & Action

    struct State {
        let post: Post
        var isLiked: Bool = false
        fileprivate var hasTrackedScreenView = false
    }

    enum Action {
        case onAppear
        case toggleLike
    }

    // MARK: - Properties

    private(set) var state: State

    private let analyticsService: AnalyticsService
    private let postCacheStore: PostCacheStore

    // MARK: - Init

    init(post: Post, analyticsService: AnalyticsService, postCacheStore: PostCacheStore) {
        self.analyticsService = analyticsService
        self.postCacheStore = postCacheStore
        self.state = State(
            post: post,
            isLiked: postCacheStore.isPostLiked(postID: post.id)
        )
    }

    // MARK: - Send

    func send(_ action: Action) {
        switch action {
        case .onAppear:
            guard !state.hasTrackedScreenView else { return }
            analyticsService.log(.screenView(screenName: .postDetail))
            state.hasTrackedScreenView = true

        case .toggleLike:
            let newValue = !state.isLiked
            do {
                try postCacheStore.setPostLiked(postID: state.post.id, isLiked: newValue)
                state.isLiked = newValue

                if newValue {
                    analyticsService.log(.postLiked(postID: state.post.id))
                } else {
                    analyticsService.log(.postUnliked(postID: state.post.id))
                }
            } catch {
                // Persistence failed — don't update UI or log analytics.
                // State remains consistent with what's actually stored.
            }
        }
    }
}
