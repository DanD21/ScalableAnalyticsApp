//
//  PostDetailViewModelTests.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

import Testing
@testable import ScalableAnalyticsApp

@MainActor
struct PostDetailViewModelTests {
    private let samplePost = Post(userId: 1, id: 42, title: "Detail", body: "Body")

    @Test func onAppearLogsScreenViewOnce() {
        let analytics = MockAnalyticsService()
        let cacheStore = MockPostCacheStore()
        let viewModel = PostDetailViewModel(
            post: samplePost, analyticsService: analytics, postCacheStore: cacheStore
        )

        viewModel.send(.onAppear)
        viewModel.send(.onAppear)

        #expect(analytics.events.count == 1)
        #expect(analytics.events.first == .screenView(screenName: .postDetail))
    }

    @Test func toggleLikeLikesThenUnlikes() {
        let analytics = MockAnalyticsService()
        let cacheStore = MockPostCacheStore()
        let viewModel = PostDetailViewModel(
            post: samplePost, analyticsService: analytics, postCacheStore: cacheStore
        )

        viewModel.send(.toggleLike)
        #expect(viewModel.state.isLiked == true)
        #expect(analytics.events.last == .postLiked(postID: 42))
        #expect(cacheStore.likedPostIDs.contains(42))

        viewModel.send(.toggleLike)
        #expect(viewModel.state.isLiked == false)
        #expect(analytics.events.last == .postUnliked(postID: 42))
        #expect(!cacheStore.likedPostIDs.contains(42))

        #expect(analytics.events.count == 2)
    }

    @Test func initLoadsLikeStateFromCache() {
        let analytics = MockAnalyticsService()
        let cacheStore = MockPostCacheStore(likedPostIDs: [42])
        let viewModel = PostDetailViewModel(
            post: samplePost, analyticsService: analytics, postCacheStore: cacheStore
        )

        #expect(viewModel.state.isLiked == true)
    }

    @Test func initDefaultsToNotLiked() {
        let analytics = MockAnalyticsService()
        let cacheStore = MockPostCacheStore()
        let viewModel = PostDetailViewModel(
            post: samplePost, analyticsService: analytics, postCacheStore: cacheStore
        )

        #expect(viewModel.state.isLiked == false)
    }

    @Test func toggleLikeDoesNothingWhenPersistenceFails() {
        let analytics = MockAnalyticsService()
        let cacheStore = MockPostCacheStore()
        cacheStore.shouldThrowOnSetLiked = true
        let viewModel = PostDetailViewModel(
            post: samplePost, analyticsService: analytics, postCacheStore: cacheStore
        )

        viewModel.send(.toggleLike)

        #expect(viewModel.state.isLiked == false)
        #expect(analytics.events.isEmpty)
    }
}
