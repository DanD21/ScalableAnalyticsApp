//
//  MockPostsRepository.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

import Foundation
@testable import ScalableAnalyticsApp

actor MockPostsRepositoryRefreshGate {
    private var hasStarted = false
    private var startedContinuation: CheckedContinuation<Void, Never>?
    private var resumeContinuation: CheckedContinuation<Void, Never>?

    func markStarted() {
        hasStarted = true
        startedContinuation?.resume()
        startedContinuation = nil
    }

    func waitUntilStarted() async {
        guard !hasStarted else { return }
        await withCheckedContinuation { continuation in
            startedContinuation = continuation
        }
    }

    func waitUntilResumed() async {
        await withCheckedContinuation { continuation in
            resumeContinuation = continuation
        }
    }

    func resume() {
        resumeContinuation?.resume()
        resumeContinuation = nil
    }
}

final class MockPostsRepository: PostsRepository {
    var result: Result<PostsFetchResult, Error>
    var refreshResult: Result<PostsFetchResult, Error>?
    var refreshGate: MockPostsRepositoryRefreshGate?

    init(result: Result<PostsFetchResult, Error>) {
        self.result = result
    }

    func fetchPosts(forceRefresh: Bool) async throws -> PostsFetchResult {
        if forceRefresh {
            if let refreshGate {
                await refreshGate.markStarted()
                await refreshGate.waitUntilResumed()
            }

            if let refreshResult {
                return try refreshResult.get()
            }
        }

        return try result.get()
    }
}
