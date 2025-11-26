//
//  WeatherConditionMap.swift
//  Weather App
//
//  Created by Kadir Duraklı on 7.10.2025.
//

import Foundation

func wmoDescription(_ code: Int) -> String {
    switch code {
    case 0: return "Clear"
        case 1, 2: return "Mostly Clear"
        case 3: return "Cloudy"
        case 45, 48: return "Fog"
        case 51, 53, 55: return "Drizzle"
        case 61, 63, 65, 80, 81, 82: return "Rain"
        case 71, 73, 75: return "Snow"
        case 95, 96, 99: return "Thunderstorm"
        default: return "—"
    }
}
