//
//  AppContainer.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation
import SwiftData

final class AppContainer {
    private let analyticsService: AnalyticsService
    private let repository: PostsRepository
    private let postCacheStore: PostCacheStore

    init(
        analyticsService: AnalyticsService,
        repository: PostsRepository,
        postCacheStore: PostCacheStore
    ) {
        self.analyticsService = analyticsService
        self.repository = repository
        self.postCacheStore = postCacheStore
    }

    static func live(modelContainer: ModelContainer) -> AppContainer {
        let cacheStore = SwiftDataPostCacheStore(modelContainer: modelContainer)
        let apiClient = URLSessionAPIClient()
        let repository = RemotePostsRepository(apiClient: apiClient, cacheStore: cacheStore)
        let analyticsService = ConsoleAnalyticsService()

        return AppContainer(
            analyticsService: analyticsService,
            repository: repository,
            postCacheStore: cacheStore
        )
    }

    func makePostsViewModel() -> PostsViewModel {
        PostsViewModel(repository: repository, analyticsService: analyticsService, postCacheStore: postCacheStore)
    }

    func makePostDetailViewModel(post: Post) -> PostDetailViewModel {
        PostDetailViewModel(
            post: post,
            analyticsService: analyticsService,
            postCacheStore: postCacheStore
        )
    }
}
