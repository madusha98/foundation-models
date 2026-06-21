# ModelTest

An iOS/macOS app exploring Apple's on-device **FoundationModels** framework. It presents a simple support chat interface where a user describes an issue and the app responds using the system language model, with tool-calling to fetch live data when needed.

## Features

- Streaming structured responses via `LanguageModelSession`
- `@Generable` + `@Guide` macros for typed output (`SupportResponse`)
- Four tools the model can invoke on demand:
  - **getCurrentWeather** — real-time conditions via Open-Meteo
  - **convertCurrency** — live exchange rates via Frankfurter
  - **getDeviceInformation** — Apple device troubleshooting steps
  - **getWikipediaSummary** — Wikipedia article summaries
- Response details panel showing tools used and token usage vs. context window size

## Requirements

- Xcode 26+
- iOS 26 / macOS 26+ (FoundationModels requires Apple Intelligence)

## Project Structure

```
ModelTest/
├── ModelTestApp.swift          # App entry point
├── ContentView.swift           # Main UI and result view
├── LanguageModelService.swift  # Session management, tool registration, streaming
├── SupportViewModel.swift      # @MainActor observable state for the UI
├── WeatherTool.swift           # getCurrentWeather tool
├── CurrencyTool.swift          # convertCurrency tool
├── DeviceInfoTool.swift        # getDeviceInformation tool
└── WikipediaTool.swift         # getWikipediaSummary tool
```

## External APIs

All APIs are free and require no authentication:

| API | Used by |
|-----|---------|
| [Open-Meteo](https://open-meteo.com) | WeatherTool (geocoding + forecast) |
| [Frankfurter](https://www.frankfurter.app) | CurrencyTool (exchange rates) |
| [Wikipedia REST API](https://en.wikipedia.org/api/rest_v1/) | WikipediaTool (page summaries) |
