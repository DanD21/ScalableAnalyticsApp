//
//  PostsViewModelTests.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

import Foundation
import Testing
@testable import ScalableAnalyticsApp

@MainActor
struct PostsViewModelTests {
    private let samplePost = Post(userId: 1, id: 10, title: "Title", body: "Body")

    @Test func postTappedLogsPostSelectedEvent() {
        let analytics = MockAnalyticsService()
        let repository = MockPostsRepository(
            result: .success(PostsFetchResult(posts: [], source: .network))
        )
        let viewModel = PostsViewModel(repository: repository, analyticsService: analytics, postCacheStore: MockPostCacheStore())

        viewModel.send(.postTapped(samplePost))

        #expect(analytics.events.count == 1)
        #expect(analytics.events.first == .postSelected(postID: 10, postTitle: "Title"))
        #expect(viewModel.state.selectedPost == samplePost)
    }

    @Test func onAppearFetchesPosts() async throws {
        let analytics = MockAnalyticsService()
        let repository = MockPostsRepository(
            result: .success(PostsFetchResult(posts: [samplePost], source: .network))
        )
        let viewModel = PostsViewModel(repository: repository, analyticsService: analytics, postCacheStore: MockPostCacheStore())

        viewModel.send(.onAppear)
        await waitUntil { viewModel.state.isLoading == false }

        #expect(viewModel.state.posts == [samplePost])
        #expect(viewModel.state.isLoading == false)
        #expect(viewModel.state.isShowingCachedBadge == false)
    }

    @Test func onAppearShowsCachedBadge() async throws {
        let analytics = MockAnalyticsService()
        let repository = MockPostsRepository(
            result: .success(PostsFetchResult(posts: [samplePost], source: .cache))
        )
        let refreshGate = MockPostsRepositoryRefreshGate()
        repository.refreshResult = .success(PostsFetchResult(posts: [samplePost], source: .network))
        repository.refreshGate = refreshGate
        let viewModel = PostsViewModel(repository: repository, analyticsService: analytics, postCacheStore: MockPostCacheStore())

        viewModel.send(.onAppear)
        await refreshGate.waitUntilStarted()

        #expect(viewModel.state.isShowingCachedBadge == true)

        await refreshGate.resume()
        await waitUntil { viewModel.state.isShowingCachedBadge == false }
    }

    @Test func onAppearClearsCachedBadgeAfterRevalidation() async throws {
        let analytics = MockAnalyticsService()
        let repository = MockPostsRepository(
            result: .success(PostsFetchResult(posts: [samplePost], source: .cache))
        )
        let refreshGate = MockPostsRepositoryRefreshGate()
        repository.refreshResult = .success(PostsFetchResult(posts: [samplePost], source: .network))
        repository.refreshGate = refreshGate
        let viewModel = PostsViewModel(repository: repository, analyticsService: analytics, postCacheStore: MockPostCacheStore())

        viewModel.send(.onAppear)
        await refreshGate.waitUntilStarted()
        await refreshGate.resume()
        await waitUntil { viewModel.state.isShowingCachedBadge == false }

        #expect(viewModel.state.isShowingCachedBadge == false)
    }

    @Test func onAppearDoesNotRefetch() async throws {
        let analytics = MockAnalyticsService()
        let repository = MockPostsRepository(
            result: .success(PostsFetchResult(posts: [samplePost], source: .network))
        )
        let viewModel = PostsViewModel(repository: repository, analyticsService: analytics, postCacheStore: MockPostCacheStore())

        viewModel.send(.onAppear)
        await waitUntil { viewModel.state.isLoading == false }
        #expect(viewModel.state.posts.count == 1)

        repository.result = .success(PostsFetchResult(posts: [], source: .network))
        viewModel.send(.onAppear)
        await Task.yield()

        #expect(viewModel.state.posts.count == 1) // not refetched
    }

    @Test func detailDismissedClearsSelection() {
        let analytics = MockAnalyticsService()
        let repository = MockPostsRepository(
            result: .success(PostsFetchResult(posts: [], source: .network))
        )
        let viewModel = PostsViewModel(repository: repository, analyticsService: analytics, postCacheStore: MockPostCacheStore())

        viewModel.send(.postTapped(samplePost))
        #expect(viewModel.state.selectedPost != nil)

        viewModel.send(.detailDismissed)
        #expect(viewModel.state.selectedPost == nil)
    }

    private func waitUntil(
        timeout: Duration = .seconds(1),
        condition: @escaping @MainActor () -> Bool
    ) async {
        let clock = ContinuousClock()
        let deadline = clock.now + timeout

        while !condition() {
            guard clock.now < deadline else {
                Issue.record("Timed out waiting for expected state change")
                return
            }
            await Task.yield()
        }
    }
}
