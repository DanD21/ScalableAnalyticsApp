//
//  PostsView.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import SwiftUI

struct PostsView: View {
    @State private var viewModel: PostsViewModel
    private let makeDetailViewModel: (Post) -> PostDetailViewModel

    init(
        viewModel: PostsViewModel,
        makeDetailViewModel: @escaping (Post) -> PostDetailViewModel
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.makeDetailViewModel = makeDetailViewModel
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Posts")
                .toolbar { toolbarContent }
                .navigationDestination(item: selectedPostBinding) { post in
                    PostDetailView(viewModel: makeDetailViewModel(post))
                }
        }
        .task {
            viewModel.send(.onAppear)
        }
        .refreshable {
            viewModel.send(.refresh)
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if viewModel.state.isLoading && viewModel.state.posts.isEmpty {
            ProgressView("Loading posts...")
        } else if let error = viewModel.state.errorMessage {
            errorView(message: error)
        } else {
            postsList
        }
    }

    private var postsList: some View {
        List(viewModel.state.posts) { post in
            Button {
                viewModel.send(.postTapped(post))
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(post.title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                        Text(post.body)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        Label("User \(post.userId)", systemImage: "person.circle")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }

                    Spacer()

                    if viewModel.state.likedPostIDs.contains(post.id) {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.pink)
                            .font(.subheadline)
                    }
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(.plain)
        }
        .listStyle(.plain)
        .overlay(alignment: .top) {
            if viewModel.state.isLoading {
                ProgressView()
                    .controlSize(.small)
                    .padding(8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, 8)
            }
        }
    }

    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("Something Went Wrong", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Retry") {
                viewModel.send(.refresh)
            }
            .buttonStyle(.bordered)
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if viewModel.state.isShowingCachedBadge {
            ToolbarItem(placement: .principal) {
                Text("Cached")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.yellow.opacity(0.2), in: Capsule())
            }
        }
        ToolbarItem(placement: .automatic) {
            Button {
                viewModel.send(.refresh)
            } label: {
                if viewModel.state.isLoading {
                    ProgressView().controlSize(.small)
                } else {
                    Image(systemName: "arrow.clockwise")
                }
            }
            .disabled(viewModel.state.isLoading)
        }
    }

    // MARK: - Bindings

    private var selectedPostBinding: Binding<Post?> {
        Binding(
            get: { viewModel.state.selectedPost },
            set: { post in
                if post == nil {
                    viewModel.send(.detailDismissed)
                }
            }
        )
    }
}
