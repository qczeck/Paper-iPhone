import UIKit
import CoreLocation

final class WeatherModule: PDFModule {
    let isRotated = false
    private let location: CLLocation?

    private var slots: [WeatherSlot] = []

    init(location: CLLocation?) {
        self.location = location
    }

    func draw(in rect: CGRect, context: CGContext) {
        var y = rect.minY

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.titleFontSize, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        ("WEATHER" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: titleAttrs)
        y += PDFLayout.titleFontSize + 8

        // Separator
        context.saveGState()
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(0.5)
        context.move(to: CGPoint(x: rect.minX, y: y))
        context.addLine(to: CGPoint(x: rect.maxX, y: y))
        context.strokePath()
        context.restoreGState()
        y += 8

        if slots.isEmpty {
            let emptyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
                .foregroundColor: UIColor.gray
            ]
            ("Weather unavailable" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: emptyAttrs)
            return
        }

        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize, weight: .medium),
            .foregroundColor: UIColor.black
        ]
        let tempAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
            .foregroundColor: UIColor.black
        ]
        let descAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.captionFontSize),
            .foregroundColor: UIColor.darkGray
        ]

        for slot in slots {
            guard y + 30 <= rect.maxY else { break }

            // Time label
            (slot.label as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: labelAttrs)
            y += PDFLayout.bodyFontSize + 2

            // Temperature
            let tempText = "\(slot.temperature)° — \(slot.description)"
            (tempText as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: descAttrs)
            y += PDFLayout.captionFontSize + 12
        }
    }

    func setupData() async {
        guard let location else {
            slots = []
            return
        }

        // Use Open-Meteo free API (no API key required)
        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&hourly=temperature_2m,weathercode&timezone=auto&forecast_days=1"

        guard let url = URL(string: urlString) else {
            slots = []
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let hourly = json["hourly"] as? [String: Any],
                  let times = hourly["time"] as? [String],
                  let temps = hourly["temperature_2m"] as? [Double],
                  let codes = hourly["weathercode"] as? [Int] else {
                slots = []
                return
            }

            let targetHours = [
                (label: "Morning", hour: "09:00"),
                (label: "Afternoon", hour: "13:00"),
                (label: "Evening", hour: "18:00")
            ]

            slots = targetHours.compactMap { target in
                guard let index = times.firstIndex(where: { $0.hasSuffix("T\(target.hour)") }),
                      index < temps.count, index < codes.count else {
                    return nil
                }
                return WeatherSlot(
                    label: target.label,
                    time: target.hour,
                    temperature: Int(temps[index].rounded()),
                    description: weatherDescription(for: codes[index]),
                    iconName: weatherIconName(for: codes[index])
                )
            }
        } catch {
            slots = []
        }
    }

    private func weatherDescription(for code: Int) -> String {
        switch code {
        case 0: return "Clear sky"
        case 1: return "Mainly clear"
        case 2: return "Partly cloudy"
        case 3: return "Overcast"
        case 45, 48: return "Foggy"
        case 51, 53, 55: return "Drizzle"
        case 61, 63, 65: return "Rain"
        case 66, 67: return "Freezing rain"
        case 71, 73, 75: return "Snowfall"
        case 77: return "Snow grains"
        case 80, 81, 82: return "Rain showers"
        case 85, 86: return "Snow showers"
        case 95: return "Thunderstorm"
        case 96, 99: return "Thunderstorm w/ hail"
        default: return "Unknown"
        }
    }

    private func weatherIconName(for code: Int) -> String {
        switch code {
        case 0, 1: return "sun.max"
        case 2: return "cloud.sun"
        case 3: return "cloud"
        case 45, 48: return "cloud.fog"
        case 51, 53, 55: return "cloud.drizzle"
        case 61, 63, 65, 80, 81, 82: return "cloud.rain"
        case 66, 67: return "cloud.sleet"
        case 71, 73, 75, 77, 85, 86: return "cloud.snow"
        case 95, 96, 99: return "cloud.bolt"
        default: return "cloud"
        }
    }
}
