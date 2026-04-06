//
//  FirebaseAnalyticsService.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation
#if canImport(FirebaseAnalytics)
import FirebaseAnalytics
#endif

/// Production analytics service that wraps Firebase Analytics.
///
/// To activate Firebase:
/// 1. Add the Firebase SDK via Swift Package Manager.
/// 2. Add `GoogleService-Info.plist` to the app target.
/// 3. Call `FirebaseApp.configure()` in the App initializer.
/// 4. Use `FirebaseAnalyticsService()` as the provider in `AppContainer`.
///
/// Without the Firebase SDK, events are logged to the console in DEBUG builds.
nonisolated struct FirebaseAnalyticsService: AnalyticsService {
    private let sanitizer: PIISanitizing

    init(sanitizer: PIISanitizing = PIISanitizer()) {
        self.sanitizer = sanitizer
    }

    func log(_ event: AnalyticsEvent) {
        let params = event.parameters.map { param in
            (param.key.rawValue, sanitizedFoundationValue(param.value))
        }
        let dict = Dictionary(uniqueKeysWithValues: params)

        #if DEBUG
        print("[Analytics] \(event.name.rawValue) \(dict)")
        #endif

        #if canImport(FirebaseAnalytics)
        Analytics.logEvent(event.name.rawValue, parameters: dict)
        #endif
    }

    private func sanitizedFoundationValue(_ value: AnalyticsValue) -> Any {
        switch value {
        case .string(let text): sanitizer.sanitize(text)
        case .int(let number): number
        }
    }
}
