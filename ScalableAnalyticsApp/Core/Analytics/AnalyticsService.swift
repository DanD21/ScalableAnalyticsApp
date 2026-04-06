//
//  AnalyticsService.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation

nonisolated protocol AnalyticsService {
    func log(_ event: AnalyticsEvent)
}
