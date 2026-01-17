//
//  WeatherServices.swift
//  WeatherAppClass
//
//  Created by Ramone Hayes on 1/15/26.
//

import Foundation

final class WeatherService {
    func fetchCurrentWeather(forCity city: String) async throws -> (cityName: String, weather: ForecastResponse) {
        let geocodingResult = try await fetchCoordinates(forCity: city)
        let weather = try await fetchWeather(latitude: geocodingResult.latitude, longitude: geocodingResult.longitude)
        return (geocodingResult.name, weather)
    }

    private func fetchCoordinates(forCity city: String) async throws -> GeocodingResult {
        var urlComponents = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        urlComponents?.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "format", value: "json")
        ]
        guard let url = urlComponents?.url else { throw NetworkError.invalidUrl }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        if let first = response.results?.first { return first }
        throw NetworkError.noResults
    }

    private func fetchWeather(latitude: Double, longitude: Double) async throws -> ForecastResponse {
        var urlComponents = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        urlComponents?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current_weather", value: "true"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weathercode"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "temperature_unit", value: "fahrenheit"),
            URLQueryItem(name: "windspeed_unit", value: "mph")
        ]
        guard let url = urlComponents?.url else { throw NetworkError.invalidUrl }
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(ForecastResponse.self, from: data)
    }
}

enum NetworkError: Error {
    case invalidUrl, invalidResponse, noResults, badStatusCode(statusCode: Int)
}
