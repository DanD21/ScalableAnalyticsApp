//
//  PostDetailView.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import SwiftUI

struct PostDetailView: View {
    @State var viewModel: PostDetailViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(viewModel.state.post.title)
                    .font(.title2)
                    .fontWeight(.semibold)

                HStack {
                    Label("User \(viewModel.state.post.userId)", systemImage: "person.circle")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer()
                }

                Divider()

                Text(viewModel.state.post.body)
                    .font(.body)
                    .lineSpacing(4)

                likeButton
            }
            .padding()
        }
        .navigationTitle("Post #\(viewModel.state.post.id)")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            viewModel.send(.onAppear)
        }
    }

    private var likeButton: some View {
        Button {
            viewModel.send(.toggleLike)
        } label: {
            Label(
                viewModel.state.isLiked ? "Liked" : "Like",
                systemImage: viewModel.state.isLiked ? "heart.fill" : "heart"
            )
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(viewModel.state.isLiked ? .pink : .accentColor)
        .symbolEffect(.bounce, value: viewModel.state.isLiked)
    }
}
