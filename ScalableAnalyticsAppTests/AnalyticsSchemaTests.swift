//
//  AnalyticsSchemaTests.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

import Testing
@testable import ScalableAnalyticsApp

struct AnalyticsSchemaTests {

    @Test func eventRawValues() {
        #expect(AnalyticsEventName.screenView.rawValue == "screen_view")
        #expect(AnalyticsEventName.postSelected.rawValue == "post_selected")
        #expect(AnalyticsEventName.postLiked.rawValue == "post_liked")
        #expect(AnalyticsEventName.postUnliked.rawValue == "post_unliked")
    }

    @Test func parameterRawValues() {
        #expect(AnalyticsParameterKey.screenName.rawValue == "screen_name")
        #expect(AnalyticsParameterKey.postID.rawValue == "post_id")
        #expect(AnalyticsParameterKey.postTitle.rawValue == "post_title")
    }

    @Test func postSelectedFactoryCreatesCorrectEvent() {
        let event = AnalyticsEvent.postSelected(postID: 42, postTitle: "Hello")
        #expect(event.name == .postSelected)
        #expect(event.parameters.count == 2)
        #expect(event == .postSelected(postID: 42, postTitle: "Hello"))
    }

    @Test func screenViewFactoryCreatesCorrectEvent() {
        let event = AnalyticsEvent.screenView(screenName: .postDetail)
        #expect(event.name == .screenView)
        #expect(event.parameters.count == 1)
    }

    @Test func eventEquality() {
        let a = AnalyticsEvent.postLiked(postID: 1)
        let b = AnalyticsEvent.postLiked(postID: 1)
        let c = AnalyticsEvent.postLiked(postID: 2)
        #expect(a == b)
        #expect(a != c)
    }
}
