//
//  MockAnalyticsService.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

@testable import ScalableAnalyticsApp

final class MockAnalyticsService: AnalyticsService {
    private(set) var events: [AnalyticsEvent] = []

    func log(_ event: AnalyticsEvent) {
        events.append(event)
    }
}
