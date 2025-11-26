//
//  WeatherViewModel.swift
//  Weather App
//
//  Created by Kadir Duraklı on 7.10.2025.
//

import Foundation
import Combine
import WeatherKit
import CoreLocation
import SwiftUI

@MainActor
class WeatherViewModel: ObservableObject {
    
    @Published var next12: [HourWeather] = []
    @Published var currentTemp: Int = 0
    @Published var conditionText: String = ""
    @Published var symbolName: String = "questionmark"
    @Published var highTemp: Int = 0
    @Published var lowTemp: Int = 0
    @Published var hourlyTemps: [Int] = []
    @Published var hourlyLabels: [String] = []
    @Published var hourlySymbols: [String] = []
    
    @ObservedObject var locationManager: LocationManager
    
    init(locationManager: LocationManager) {
        self.locationManager = locationManager
    }
    
    private let service = WeatherService.shared
    
    func loadWeather() async {
        
        guard let loc = locationManager.lastLocation else {
            print("Location not found")
            return
        }
        
        do {
            let weather = try await service.weather(for: loc)
            
            let current = weather.currentWeather
            currentTemp = Int(current.temperature.converted(to: .celsius).value.rounded())
            conditionText = current.condition.description
            symbolName = current.symbolName
            
            if let today = weather.dailyForecast.forecast.first {
                highTemp = Int(today.highTemperature.converted(to: .celsius).value.rounded())
                lowTemp = Int(today.lowTemperature.converted(to: .celsius).value.rounded())
            }
            
            let now = Date()
            print(now)
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH"
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            print("Time:", formatter.string(from: now))
            var time = formatter.string(from: now)

            // Saat etiketleri
            let df = DateFormatter()
            df.locale = .current
            df.dateFormat = "h a"
            
            var count = 0
            
            for i in weather.hourlyForecast.forecast {
                
                if (time == formatter.string(from: i.date)) {
                    next12 = Array(weather.hourlyForecast.forecast[count..<min(count + 12, weather.hourlyForecast.forecast.count)])
                    break;
                }
                count += 1
            }
            
            print(next12)
            
            self.hourlyLabels = next12.enumerated().map { idx, h in
                idx == 0 ? "Now" : df.string(from: h.date)
            }

            
            self.hourlyTemps = next12.map { h in
                Int(h.temperature.converted(to: .celsius).value.rounded())
            }

           
            self.hourlySymbols = next12.map { h in
                h.symbolName
            }
            
        } catch {
            print("WeatherKit Error: \(error.localizedDescription)")
        }
    }
}
