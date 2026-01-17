//
//  WeatherModel.swift
//  WeatherAppClass
//
//  Created by Ramone Hayes on 1/15/26.
//

import SwiftUI

struct GeocodingResponse: Codable {
    let results: [GeocodingResult]?
}

struct GeocodingResult: Codable {
    let name: String
    let latitude: Double
    let longitude: Double
}

struct ForecastResponse: Codable {
    let current_weather: CurrentWeather
    let daily: DailyData
}

struct CurrentWeather: Codable {
    let temperature: Double
    let windspeed: Double
    let weathercode: Int
}

struct DailyData: Codable {
    let time: [String]
    let temperature_2m_max: [Double]
    let temperature_2m_min: [Double]
    let weathercode: [Int]
}

struct DayForecast: Identifiable {
    let id = UUID()
    let day: String
    let highTemp: String
    let lowTemp: String
    let iconName: String
}
