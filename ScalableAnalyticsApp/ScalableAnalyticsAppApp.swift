//
//  ScalableAnalyticsAppApp.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import SwiftUI
import SwiftData

@main
struct ScalableAnalyticsAppApp: App {
    private let container: AppContainer

    init() {
        do {
            let schema = Schema([CachedPost.self])
            let config = ModelConfiguration("PostsCache", schema: schema, isStoredInMemoryOnly: false)
            let modelContainer = try ModelContainer(for: schema, configurations: [config])
            self.container = AppContainer.live(modelContainer: modelContainer)
        } catch {
            fatalError("Failed to create model container: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            PostsView(
                viewModel: container.makePostsViewModel(),
                makeDetailViewModel: { post in
                    container.makePostDetailViewModel(post: post)
                }
            )
        }
    }
}
