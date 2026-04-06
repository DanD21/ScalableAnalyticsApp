//
//  APIClient.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation

nonisolated protocol APIClient: Sendable {
    func fetchPosts() async throws -> [Post]
}

enum APIClientError: Error, LocalizedError, Equatable {
    case invalidResponse
    case hostNotFound
    case notConnectedToInternet
    case requestTimedOut
    case decodingFailed
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidResponse:        "The server returned an invalid response."
        case .hostNotFound:           "Could not reach the server. Check your connection."
        case .notConnectedToInternet: "No internet connection. Please reconnect and retry."
        case .requestTimedOut:        "The request timed out. Please try again."
        case .decodingFailed:         "Received data could not be decoded."
        case .unknown:                "An unexpected network error occurred."
        }
    }
}
