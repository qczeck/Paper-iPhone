import UIKit
import WeatherKit
import CoreLocation

final class WeatherModule: PDFModule {
    let isRotated = false

    private var slots: [WeatherSlot] = []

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

        let slotHeight = min(70.0, (rect.height - (y - rect.minY)) / CGFloat(slots.count))

        for slot in slots {
            guard y + slotHeight <= rect.maxY else { break }

            // Time label
            (slot.label as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: labelAttrs)
            y += PDFLayout.bodyFontSize + 2

            // Weather icon (SF Symbol rendered as image)
            if let iconImage = UIImage(systemName: slot.iconName)?.withTintColor(.black, renderingMode: .alwaysOriginal) {
                let iconSize: CGFloat = 20
                let iconRect = CGRect(x: rect.minX, y: y, width: iconSize, height: iconSize)
                iconImage.draw(in: iconRect)

                // Temperature next to icon
                let tempText = "\(slot.temperature)°"
                (tempText as NSString).draw(at: CGPoint(x: rect.minX + iconSize + 6, y: y + 2), withAttributes: tempAttrs)

                y += iconSize + 2
            }

            // Description
            (slot.description as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: descAttrs)
            y += PDFLayout.captionFontSize + 12
        }
    }

    func setupData() async {
        do {
            let locationManager = CLLocationManager()
            guard let location = locationManager.location else {
                slots = sampleSlots()
                return
            }
            let weather = try await WeatherService.shared.weather(for: location)
            let hourly = weather.hourlyForecast.forecast

            let calendar = Calendar.current
            let now = Date()
            let today = calendar.startOfDay(for: now)

            let targetHours = [
                (label: "Morning", hour: 9),
                (label: "Afternoon", hour: 13),
                (label: "Evening", hour: 18)
            ]

            slots = targetHours.compactMap { target in
                guard let targetDate = calendar.date(bySettingHour: target.hour, minute: 0, second: 0, of: today) else {
                    return nil
                }
                // Find nearest forecast
                let nearest = hourly.min { abs($0.date.timeIntervalSince(targetDate)) < abs($1.date.timeIntervalSince(targetDate)) }
                guard let forecast = nearest else { return nil }

                return WeatherSlot(
                    label: target.label,
                    time: String(format: "%02d:00", target.hour),
                    temperature: Int(forecast.temperature.value),
                    description: forecast.condition.description,
                    iconName: weatherIconName(for: forecast.condition)
                )
            }
        } catch {
            slots = sampleSlots()
        }
    }

    private func sampleSlots() -> [WeatherSlot] {
        [
            WeatherSlot(label: "Morning", time: "09:00", temperature: 0, description: "No data", iconName: "questionmark"),
            WeatherSlot(label: "Afternoon", time: "13:00", temperature: 0, description: "No data", iconName: "questionmark"),
            WeatherSlot(label: "Evening", time: "18:00", temperature: 0, description: "No data", iconName: "questionmark")
        ]
    }

    private func weatherIconName(for condition: WeatherCondition) -> String {
        switch condition {
        case .clear: return "sun.max"
        case .cloudy: return "cloud"
        case .mostlyClear: return "sun.max"
        case .mostlyCloudy: return "cloud.sun"
        case .partlyCloudy: return "cloud.sun"
        case .rain, .heavyRain: return "cloud.rain"
        case .drizzle: return "cloud.drizzle"
        case .snow, .heavySnow: return "cloud.snow"
        case .sleet: return "cloud.sleet"
        case .thunderstorms: return "cloud.bolt"
        case .windy: return "wind"
        case .foggy, .haze: return "cloud.fog"
        default: return "cloud"
        }
    }
}
