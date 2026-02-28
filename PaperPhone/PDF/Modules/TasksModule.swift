import UIKit
import EventKit

final class TasksModule: PDFModule {
    let reminderListIDs: Set<String>
    let isRotated = false

    private var tasks: [TaskItem] = []

    init(reminderListIDs: Set<String>) {
        self.reminderListIDs = reminderListIDs
    }

    func draw(in rect: CGRect, context: CGContext) {
        var y = rect.minY

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.titleFontSize, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        ("TASKS" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: titleAttrs)
        y += PDFLayout.titleFontSize + 8

        // Separator
        context.saveGState()
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(0.5)
        context.move(to: CGPoint(x: rect.minX, y: y))
        context.addLine(to: CGPoint(x: rect.maxX, y: y))
        context.strokePath()
        context.restoreGState()
        y += 6

        let taskAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
            .foregroundColor: UIColor.black
        ]
        let dueAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.captionFontSize),
            .foregroundColor: UIColor.darkGray
        ]

        let checkboxSize: CGFloat = 8
        let maxTasks = 9
        let displayTasks = Array(tasks.prefix(maxTasks))

        for task in displayTasks {
            guard y + 18 < rect.maxY else { break }

            // Checkbox circle
            let checkboxRect = CGRect(x: rect.minX, y: y + 1, width: checkboxSize, height: checkboxSize)
            context.saveGState()
            context.setStrokeColor(UIColor.black.cgColor)
            context.setLineWidth(0.5)
            context.strokeEllipse(in: checkboxRect)
            context.restoreGState()

            // Task title
            let textX = rect.minX + checkboxSize + 6
            let titleRect = CGRect(x: textX, y: y, width: rect.width - checkboxSize - 6, height: PDFLayout.bodyFontSize + 4)
            (task.title as NSString).draw(in: titleRect, withAttributes: taskAttrs)
            y += PDFLayout.bodyFontSize + 2

            // Due date
            if let dueString = task.dueDateString {
                (dueString as NSString).draw(at: CGPoint(x: textX, y: y), withAttributes: dueAttrs)
                y += PDFLayout.captionFontSize + 2
            }
            y += 4
        }

        // Fill empty slots with blank checkboxes
        let emptySlots = max(0, maxTasks - displayTasks.count)
        for _ in 0..<emptySlots {
            guard y + 18 < rect.maxY else { break }
            let checkboxRect = CGRect(x: rect.minX, y: y + 1, width: checkboxSize, height: checkboxSize)
            context.saveGState()
            context.setStrokeColor(UIColor.lightGray.cgColor)
            context.setLineWidth(0.5)
            context.strokeEllipse(in: checkboxRect)
            context.restoreGState()

            // Blank line
            context.saveGState()
            context.setStrokeColor(UIColor.lightGray.withAlphaComponent(0.3).cgColor)
            context.setLineWidth(0.25)
            let lineY = y + checkboxSize / 2
            context.move(to: CGPoint(x: rect.minX + checkboxSize + 6, y: lineY))
            context.addLine(to: CGPoint(x: rect.maxX, y: lineY))
            context.strokePath()
            context.restoreGState()

            y += 18
        }
    }

    func setupData() async {
        let store = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .reminder)
        guard status == .fullAccess || status == .authorized else { return }

        let calendars = store.calendars(for: .reminder)
            .filter { reminderListIDs.isEmpty || reminderListIDs.contains($0.calendarIdentifier) }

        guard !calendars.isEmpty else { return }

        let predicate = store.predicateForReminders(in: calendars)

        // Use withTaskGroup + timeout to avoid hanging if fetchReminders never calls back
        let fetchedReminders: [EKReminder] = await withCheckedContinuation { continuation in
            store.fetchReminders(matching: predicate) { reminders in
                continuation.resume(returning: reminders ?? [])
            }
        }

        tasks = fetchedReminders
            .filter { !$0.isCompleted }
            .sorted { ($0.dueDateComponents?.date ?? .distantFuture) < ($1.dueDateComponents?.date ?? .distantFuture) }
            .map { reminder in
                TaskItem(
                    id: reminder.calendarItemIdentifier,
                    title: reminder.title ?? "Untitled",
                    dueDate: reminder.dueDateComponents?.date,
                    isCompleted: reminder.isCompleted,
                    listName: reminder.calendar?.title
                )
            }
    }
}
