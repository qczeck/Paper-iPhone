import Foundation

struct WeatherForecast {
    let slots: [WeatherSlot]
}

struct WeatherSlot: Identifiable {
    let id = UUID()
    let label: String       // "Morning", "Afternoon", "Evening"
    let time: String         // "09:00", "12:00", "18:00"
    let temperature: Int     // Celsius
    let description: String  // "Sunny", "Cloudy", etc.
    let iconName: String     // SF Symbol name
}
