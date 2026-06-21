//
//  SupportViewModel.swift
//  ModelTest
//
//  Created by Madusha Lakruwan on 2026-06-17.
//

import Combine
import Foundation
import FoundationModels

@MainActor
final class SupportViewModel: ObservableObject {
    @Published var response: SupportResponse.PartiallyGenerated?
    @Published var isStreaming = false
    @Published var errorMessage: String?
    @Published var tokenCount: Int = 0
    @Published var toolsUsed: [String] = []

    private let modelService = LanguageModelService()

    var contextSize: Int { modelService.contextSize }

    func send(_ input: String) async {
        let prompt = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty, !isStreaming else { return }

        response = nil
        isStreaming = true
        errorMessage = nil
        toolsUsed = []

        defer { isStreaming = false }

        do {
            let stream = modelService.streamResponse(to: prompt)
            for try await snapshot in stream {
                response = snapshot.content
            }
            tokenCount = await modelService.tokenCount()
            toolsUsed = extractToolsUsed()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func reset() {
        response = nil
        errorMessage = nil
        tokenCount = 0
        toolsUsed = []
        modelService.reset()
    }

    private func extractToolsUsed() -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for entry in modelService.transcript {
            if case let .toolCalls(calls) = entry {
                for call in calls where seen.insert(call.toolName).inserted {
                    result.append(call.toolName)
                }
            }
        }
        return result
    }
}
