//
//  CurrencyTool.swift
//  ModelTest
//
//  Created by Madusha Lakruwan on 2026-06-18.
//

import Foundation
import FoundationModels
import OSLog

struct CurrencyTool: Tool {
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "ModelTest",
        category: "CurrencyTool"
    )

    let name = "convertCurrency"
    let description = "Converts an amount from one currency to another using live exchange rates. Use this for any currency conversion or exchange rate question."

    @Generable
    struct Arguments {
        @Guide(description: "The amount to convert, e.g. 100")
        var amount: Double

        @Guide(description: "The source currency ISO 4217 code, e.g. USD, EUR, GBP, JPY")
        var from: String

        @Guide(description: "The target currency ISO 4217 code, e.g. USD, EUR, GBP, JPY")
        var to: String
    }

    func call(arguments: Arguments) async throws -> String {
        logger.info("Tool called: \(name, privacy: .public), \(arguments.amount) \(arguments.from, privacy: .public) -> \(arguments.to, privacy: .public)")

        let from = arguments.from.uppercased()
        let to = arguments.to.uppercased()

        let url = URL(string: "https://api.frankfurter.app/latest?amount=\(arguments.amount)&from=\(from)&to=\(to)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(FrankfurterResponse.self, from: data)

        guard let convertedAmount = response.rates[to] else {
            throw CurrencyError.unsupportedCurrency(to)
        }

        return """
        \(arguments.amount) \(from) = \(String(format: "%.2f", convertedAmount)) \(to)
        Rate: 1 \(from) = \(String(format: "%.4f", convertedAmount / arguments.amount)) \(to)
        Date: \(response.date)
        """
    }
}

// MARK: - Errors

private enum CurrencyError: LocalizedError {
    case unsupportedCurrency(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedCurrency(let code):
            return "Currency '\(code)' is not supported by Frankfurter."
        }
    }
}

// MARK: - Decodable models

private struct FrankfurterResponse: Decodable {
    let amount: Double
    let base: String
    let date: String
    let rates: [String: Double]
}
