//
//  WeatherTool.swift
//  ModelTest
//
//  Created by Madusha Lakruwan on 2026-06-18.
//

import Foundation
import FoundationModels
import OSLog

struct WeatherTool: Tool {
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "ModelTest",
        category: "WeatherTool"
    )

    let name = "getCurrentWeather"
    let description = "Returns real-time weather conditions for a given city or location."

    @Generable
    struct Arguments {
        @Guide(description: "The city or location name, e.g. 'London', 'New York', 'Tokyo'")
        var location: String
    }

    func call(arguments: Arguments) async throws -> String {
        logger.info("Tool called: \(name, privacy: .public), location: \(arguments.location, privacy: .public)")

        let place = try await geocode(arguments.location)
        let current = try await fetchWeather(latitude: place.latitude, longitude: place.longitude)

        return """
        Location: \(place.name)\(place.country.map { ", \($0)" } ?? "")
        Condition: \(weatherDescription(for: current.weatherCode))
        Temperature: \(current.temperature)°C (feels like \(current.apparentTemperature)°C)
        Humidity: \(current.humidity)%
        Wind Speed: \(current.windSpeed) km/h
        """
    }

    // MARK: - Private helpers

    private func geocode(_ location: String) async throws -> GeoPlace {
        let encoded = location.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? location
        let url = URL(string: "https://geocoding-api.open-meteo.com/v1/search?name=\(encoded)&count=1&language=en&format=json")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        guard let place = response.results?.first else {
            throw WeatherError.locationNotFound(location)
        }
        return place
    }

    private func fetchWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        let urlString = "https://api.open-meteo.com/v1/forecast" +
            "?latitude=\(latitude)&longitude=\(longitude)" +
            "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code" +
            "&timezone=auto"
        let url = URL(string: urlString)!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(WeatherResponse.self, from: data)
        guard let current = response.current else {
            throw WeatherError.noData
        }
        return current
    }

    private func weatherDescription(for code: Int) -> String {
        switch code {
        case 0:       return "Clear sky"
        case 1:       return "Mainly clear"
        case 2:       return "Partly cloudy"
        case 3:       return "Overcast"
        case 45, 48:  return "Foggy"
        case 51...55: return "Drizzle"
        case 61...65: return "Rain"
        case 71...75: return "Snow"
        case 80...82: return "Rain showers"
        case 95:      return "Thunderstorm"
        case 96, 99:  return "Thunderstorm with hail"
        default:      return "Unknown"
        }
    }
}

// MARK: - Errors

private enum WeatherError: LocalizedError {
    case locationNotFound(String)
    case noData

    var errorDescription: String? {
        switch self {
        case .locationNotFound(let loc): return "Location '\(loc)' not found."
        case .noData: return "No weather data available."
        }
    }
}

// MARK: - Decodable models

private struct GeocodingResponse {
    let results: [GeoPlace]?
    private enum CodingKeys: CodingKey { case results }
    // Explicit nonisolated init breaks the @MainActor conformance inference from @Generable context.
    nonisolated init(from decoder: any Decoder) throws {
        results = try decoder.container(keyedBy: CodingKeys.self)
            .decodeIfPresent([GeoPlace].self, forKey: .results)
    }
}
extension GeocodingResponse: Decodable {}

private struct GeoPlace: Decodable, Sendable {
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
}

private struct WeatherResponse {
    let current: CurrentWeather?
    private enum CodingKeys: CodingKey { case current }
    nonisolated init(from decoder: any Decoder) throws {
        current = try decoder.container(keyedBy: CodingKeys.self)
            .decodeIfPresent(CurrentWeather.self, forKey: .current)
    }
}
extension WeatherResponse: Decodable {}

private struct CurrentWeather: Decodable {
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let windSpeed: Double
    let weatherCode: Int

    enum CodingKeys: String, CodingKey {
        case temperature = "temperature_2m"
        case apparentTemperature = "apparent_temperature"
        case humidity = "relative_humidity_2m"
        case windSpeed = "wind_speed_10m"
        case weatherCode = "weather_code"
    }
}
