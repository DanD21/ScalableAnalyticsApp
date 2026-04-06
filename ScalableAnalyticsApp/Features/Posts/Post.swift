//
//  Post.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation

nonisolated struct Post: Codable, Identifiable, Hashable, Sendable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}
