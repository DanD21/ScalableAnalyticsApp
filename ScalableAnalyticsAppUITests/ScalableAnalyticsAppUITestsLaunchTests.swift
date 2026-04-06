//
//  ScalableAnalyticsAppUITestsLaunchTests.swift
//  ScalableAnalyticsAppUITests
//
//  Created by Dan Danilescu on 02.04.2026.
//

import XCTest

final class ScalableAnalyticsAppUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launch()

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
