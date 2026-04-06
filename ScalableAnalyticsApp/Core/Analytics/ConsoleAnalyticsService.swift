//
//  ConsoleAnalyticsService.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation

nonisolated struct ConsoleAnalyticsService: AnalyticsService {
    private let sanitizer: PIISanitizing

    init(sanitizer: PIISanitizing = PIISanitizer()) {
        self.sanitizer = sanitizer
    }

    func log(_ event: AnalyticsEvent) {
        let params = event.parameters.map { param in
            (param.key.rawValue, sanitizedFoundationValue(param.value))
        }
        let dict = Dictionary(uniqueKeysWithValues: params)
        print("[Analytics] \(event.name.rawValue) \(dict)")
    }

    private func sanitizedFoundationValue(_ value: AnalyticsValue) -> Any {
        switch value {
        case .string(let text): sanitizer.sanitize(text)
        case .int(let number): number
        }
    }
}
