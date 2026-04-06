//
//  PIISanitizer.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation
import CryptoKit

// MARK: - Protocol

nonisolated protocol PIISanitizing: Sendable {
    func sanitize(_ value: String) -> String
}

// MARK: - Implementation

nonisolated struct PIISanitizer: PIISanitizing {
    private static let maxLength = 100

    private static let emailPattern =
        #"[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}"#

    private static let phonePattern =
        #"\+?[\d\s\-\(\)]{7,15}"#

    func sanitize(_ value: String) -> String {
        let normalized = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\n", with: " ")

        if Self.containsEmail(normalized) || Self.containsPhone(normalized) {
            return Self.hash(normalized)
        }

        if normalized.count > Self.maxLength {
            return String(normalized.prefix(Self.maxLength))
        }

        return normalized
    }

    // MARK: - PII Detection

    private static func containsEmail(_ value: String) -> Bool {
        value.range(of: emailPattern, options: .regularExpression) != nil
    }

    private static func containsPhone(_ value: String) -> Bool {
        value.range(of: phonePattern, options: .regularExpression) != nil
    }

    // MARK: - Hashing

    nonisolated static func hash(_ value: String) -> String {
        let digest = SHA256.hash(data: Data(value.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
