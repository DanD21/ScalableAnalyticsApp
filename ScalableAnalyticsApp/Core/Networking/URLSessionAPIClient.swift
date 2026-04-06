//
//  URLSessionAPIClient.swift
//  ScalableAnalyticsApp
//
//  Created by Dan Danilescu on 03.04.2026.
//

import Foundation

nonisolated struct URLSessionAPIClient: APIClient {
    private let session: URLSession
    private let baseURL: URL

    init(
        session: URLSession = .shared,
        baseURL: URL = URL(string: "https://jsonplaceholder.typicode.com")!
    ) {
        self.session = session
        self.baseURL = baseURL
    }

    func fetchPosts() async throws -> [Post] {
        let url = baseURL.appending(path: "posts")
        do {
            let (data, response) = try await session.data(from: url)
            try validate(response)
            return try JSONDecoder().decode([Post].self, from: data)
        } catch let error as APIClientError {
            throw error
        } catch let error as URLError {
            throw mapURLError(error)
        } catch is DecodingError {
            throw APIClientError.decodingFailed
        } catch {
            throw APIClientError.unknown
        }
    }

    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw APIClientError.invalidResponse
        }
    }

    private func mapURLError(_ error: URLError) -> APIClientError {
        switch error.code {
        case .cannotFindHost, .dnsLookupFailed:
            .hostNotFound
        case .notConnectedToInternet, .internationalRoamingOff, .dataNotAllowed:
            .notConnectedToInternet
        case .timedOut:
            .requestTimedOut
        default:
            .unknown
        }
    }
}
