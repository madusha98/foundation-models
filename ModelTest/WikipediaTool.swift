//
//  WikipediaTool.swift
//  ModelTest
//
//  Created by Madusha Lakruwan on 2026-06-18.
//

import Foundation
import FoundationModels
import OSLog

struct WikipediaTool: Tool {
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "ModelTest",
        category: "WikipediaTool"
    )

    let name = "getWikipediaSummary"
    let description = "Fetches a concise summary of a topic from Wikipedia. Use this when the user asks about a person, place, event, concept, or any factual topic you are uncertain about."

    @Generable
    struct Arguments {
        @Guide(description: "The topic to look up, e.g. 'Eiffel Tower', 'photosynthesis', 'Alan Turing'")
        var topic: String
    }

    func call(arguments: Arguments) async throws -> String {
        logger.info("Tool called: \(name, privacy: .public), topic: \(arguments.topic, privacy: .public)")

        let slug = arguments.topic
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "_")
        guard let encoded = slug.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://en.wikipedia.org/api/rest_v1/page/summary/\(encoded)")
        else {
            throw WikipediaError.invalidTopic(arguments.topic)
        }

        var request = URLRequest(url: url)
        request.setValue("ModelTest/1.0 (demo app)", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, http.statusCode == 404 {
            throw WikipediaError.notFound(arguments.topic)
        }

        let page = try JSONDecoder().decode(WikipediaPage.self, from: data)

        var result = "Title: \(page.title)\n"
        if let description = page.description {
            result += "Description: \(description)\n"
        }
        result += "\n\(page.extract)"
        return result
    }
}

// MARK: - Errors

private enum WikipediaError: LocalizedError {
    case invalidTopic(String)
    case notFound(String)

    var errorDescription: String? {
        switch self {
        case .invalidTopic(let t): return "'\(t)' is not a valid topic."
        case .notFound(let t): return "No Wikipedia article found for '\(t)'."
        }
    }
}

// MARK: - Decodable models

private struct WikipediaPage: Decodable {
    let title: String
    let description: String?
    let extract: String
}
