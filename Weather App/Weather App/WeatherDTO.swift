import Foundation

struct WeatherResponseDTO: Decodable {
    let currentWeather : CurrentWeatherDTO
    let hourly: HourlyDTO
    let daily: DailyDTO
    
    enum CodingKeys: String, CodingKey {
        case currentWeather = "current_weather"
        case hourly
        case daily
        
    }
}

struct CurrentWeatherDTO: Decodable {
    let temperature: Double
    let time: String
    let weathercode: Int
}

struct HourlyDTO: Decodable {
    let time: [String]
    let temperature: [Double]
    let weathercode: [Int]?
    
    enum CodingKeys: String, CodingKey {
        case time
        case temperature = "temperature_2m"
        case weathercode
    }
}

struct DailyDTO: Decodable {
    let time: [String]
    let maxTemp: [Double]
    let minTemp: [Double]
    
    enum CodingKeys: String, CodingKey {
        case time
        case maxTemp = "temperature_2m_max"
        case minTemp = "temperature_2m_min"
    }
}


