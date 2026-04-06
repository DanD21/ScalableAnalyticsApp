//
//  ScalableAnalyticsAppUITests.swift
//  ScalableAnalyticsAppUITests
//
//  Created by Dan Danilescu on 02.04.2026.
//

import XCTest

final class ScalableAnalyticsAppUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
