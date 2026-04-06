//
//  AnalyticsSchema.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation

// MARK: - Event Names

nonisolated enum AnalyticsEventName: String, Sendable {
    case screenView    = "screen_view"
    case postSelected  = "post_selected"
    case postLiked     = "post_liked"
    case postUnliked   = "post_unliked"
}

// MARK: - Parameter Keys

nonisolated enum AnalyticsParameterKey: String, Sendable {
    case screenName = "screen_name"
    case postID     = "post_id"
    case postTitle  = "post_title"
}

// MARK: - Screen Names

nonisolated enum ScreenName: String, Sendable {
    case postDetail = "post_detail"
}

// MARK: - Typed Values

nonisolated enum AnalyticsValue: Equatable, Sendable {
    case string(String)
    case int(Int)
}

// MARK: - Parameter

nonisolated struct AnalyticsParameter: Equatable, Sendable {
    let key: AnalyticsParameterKey
    let value: AnalyticsValue
}

// MARK: - Event

nonisolated struct AnalyticsEvent: Equatable, Sendable {
    let name: AnalyticsEventName
    let parameters: [AnalyticsParameter]

    static func screenView(screenName: ScreenName) -> AnalyticsEvent {
        AnalyticsEvent(name: .screenView, parameters: [
            AnalyticsParameter(key: .screenName, value: .string(screenName.rawValue))
        ])
    }

    static func postSelected(postID: Int, postTitle: String) -> AnalyticsEvent {
        AnalyticsEvent(name: .postSelected, parameters: [
            AnalyticsParameter(key: .postID, value: .int(postID)),
            AnalyticsParameter(key: .postTitle, value: .string(postTitle))
        ])
    }

    static func postLiked(postID: Int) -> AnalyticsEvent {
        AnalyticsEvent(name: .postLiked, parameters: [
            AnalyticsParameter(key: .postID, value: .int(postID))
        ])
    }

    static func postUnliked(postID: Int) -> AnalyticsEvent {
        AnalyticsEvent(name: .postUnliked, parameters: [
            AnalyticsParameter(key: .postID, value: .int(postID))
        ])
    }
}
