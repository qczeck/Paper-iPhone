import UIKit
import EventKit

final class CalendarModule: PDFModule {
    let calendarIDs: Set<String>
    let isRotated = true

    private var events: [CalendarEvent] = []

    init(calendarIDs: Set<String>) {
        self.calendarIDs = calendarIDs
    }

    func draw(in rect: CGRect, context: CGContext) {
        var y = rect.minY

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.titleFontSize, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        ("CALENDAR" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: titleAttrs)
        y += PDFLayout.titleFontSize + 8

        // Separator line
        context.saveGState()
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(0.5)
        context.move(to: CGPoint(x: rect.minX, y: y))
        context.addLine(to: CGPoint(x: rect.maxX, y: y))
        context.strokePath()
        context.restoreGState()
        y += 6

        // Events (up to 6)
        let timeAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.captionFontSize),
            .foregroundColor: UIColor.darkGray
        ]
        let eventAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
            .foregroundColor: UIColor.black
        ]

        let displayEvents = Array(events.prefix(6))
        for event in displayEvents {
            guard y + 24 < rect.maxY else { break }

            (event.timeString as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: timeAttrs)
            y += PDFLayout.captionFontSize + 2

            let titleRect = CGRect(x: rect.minX, y: y, width: rect.width, height: PDFLayout.bodyFontSize + 4)
            (event.title as NSString).draw(in: titleRect, withAttributes: eventAttrs)
            y += PDFLayout.bodyFontSize + 8
        }

        if events.isEmpty {
            let emptyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
                .foregroundColor: UIColor.gray
            ]
            ("No events today" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: emptyAttrs)
        }
    }

    func setupData() async {
        let store = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .event)
        guard status == .fullAccess || status == .authorized else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }

        let predicate = store.predicateForEvents(withStart: startOfDay, end: endOfDay, calendars: nil)
        let ekEvents = store.events(matching: predicate)

        events = ekEvents
            .filter { calendarIDs.isEmpty || calendarIDs.contains($0.calendar.calendarIdentifier) }
            .sorted { $0.startDate < $1.startDate }
            .map { event in
                CalendarEvent(
                    id: event.eventIdentifier,
                    title: event.title,
                    startDate: event.startDate,
                    endDate: event.endDate,
                    isAllDay: event.isAllDay,
                    calendarColor: nil
                )
            }
    }
}
