//
//  LanguageModelService.swift
//  ModelTest
//
//  Created by Madusha Lakruwan on 2026-06-17.
//

import FoundationModels

@Generable
struct SupportResponse {
    @Guide(description: "A short title for the response")
    var title: String

    @Guide(description: "A clear, friendly response to the user's message")
    var answer: String
}

final class LanguageModelService {
    private var session: LanguageModelSession

    private static let tools: [any Tool] = [WeatherTool(), DeviceInfoTool(), CurrencyTool(), WikipediaTool()]
    private static let instructions = """
    Answer without tools unless the user's latest message clearly requires one.

    Use getCurrentWeather only for current weather or forecasts.
    Use getDeviceInformation only for troubleshooting an iPhone, iPad, or Mac.
    Use convertCurrency only for currency conversion or exchange rate questions.
    Use getWikipediaSummary for factual questions about people, places, events, or concepts you are uncertain about.

    Never call a tool for greetings, general questions, coding questions, explanations, or keyword mentions alone.
    Never invent tool results.
    """

    init() {
        session = LanguageModelSession(
            tools: Self.tools,
            instructions: Self.instructions
        )
    }

    var contextSize: Int { SystemLanguageModel.default.contextSize }

    var transcript: Transcript { session.transcript }

    func tokenCount() async -> Int {
        let model = SystemLanguageModel.default
        let transcriptTokens = (try? await model.tokenCount(for: session.transcript)) ?? 0
        let toolTokens = (try? await model.tokenCount(for: Self.tools)) ?? 0
        return transcriptTokens + toolTokens
    }

    func streamResponse(to input: String) -> LanguageModelSession.ResponseStream<SupportResponse> {
        session.streamResponse(to: input, generating: SupportResponse.self)
    }

    func reset() {
        session = LanguageModelSession(
            tools: Self.tools,
            instructions: Self.instructions
        )
    }
}
