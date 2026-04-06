//
//  PIISanitizerTests.swift
//  ScalableAnalyticsAppTests
//
//  Created by Dan Danilescu on 04.04.2026.
//

import Testing
@testable import ScalableAnalyticsApp

struct PIISanitizerTests {
    private let sanitizer = PIISanitizer()

    @Test func hashesEmail() {
        let result = sanitizer.sanitize("john.doe@example.com")
        #expect(result != "john.doe@example.com")
        #expect(result.count == 64) // SHA-256 hex
    }

    @Test func hashesPhone() {
        let result = sanitizer.sanitize("+1 (555) 123-4567")
        #expect(result != "+1 (555) 123-4567")
        #expect(result.count == 64)
    }

    @Test func passesNonPIIThrough() {
        let result = sanitizer.sanitize("my_feature")
        #expect(result == "my_feature")
    }

    @Test func trimsAndNormalizesWhitespace() {
        let result = sanitizer.sanitize("  hello\nworld  ")
        #expect(result == "hello world")
    }

    @Test func truncatesLongStrings() {
        let input = String(repeating: "a", count: 120)
        let result = sanitizer.sanitize(input)
        #expect(result.count == 100)
    }

    @Test func hashIsDeterministic() {
        let first = PIISanitizer.hash("user@example.com")
        let second = PIISanitizer.hash("user@example.com")
        #expect(first == second)
        #expect(first.count == 64)
    }

    @Test func doesNotFalsePositiveOnShortNumbers() {
        let result = sanitizer.sanitize("Post ID 12345")
        #expect(result == "Post ID 12345")
    }
}
