import UIKit

final class PDFGenerator {
    private let appState: AppState

    init(appState: AppState) {
        self.appState = appState
    }

    /// Generate PDF data from the current app state.
    func generate() async -> Data {
        // Build ordered list of modules for the 8-cell grid
        let modules = buildModuleList()
        var mapModule: MapModule?
        if appState.isMapsEnabled {
            mapModule = MapModule(
                originText: appState.mapOriginText,
                destinationText: appState.mapDestinationText
            )
        }

        // Setup data for all modules concurrently with a timeout
        await withTaskGroup(of: Void.self) { group in
            for module in modules {
                group.addTask {
                    // 10 second timeout per module
                    try? await withThrowingTaskGroup(of: Void.self) { inner in
                        inner.addTask { await module.setupData() }
                        inner.addTask {
                            try await Task.sleep(for: .seconds(10))
                            throw CancellationError()
                        }
                        try await inner.next()
                        inner.cancelAll()
                    }
                }
            }
            if let mapModule {
                group.addTask {
                    try? await withThrowingTaskGroup(of: Void.self) { inner in
                        inner.addTask { await mapModule.setupData() }
                        inner.addTask {
                            try await Task.sleep(for: .seconds(15))
                            throw CancellationError()
                        }
                        try await inner.next()
                        inner.cancelAll()
                    }
                }
            }
        }

        // Render PDF
        let renderer = UIGraphicsPDFRenderer(bounds: PDFLayout.pageRect)
        let data = renderer.pdfData { pdfContext in
            // Page 1: Module grid
            pdfContext.beginPage()
            let cgContext = pdfContext.cgContext

            for (index, module) in modules.enumerated() {
                let rect = PDFLayout.contentRect(at: index)
                cgContext.saveGState()

                // Clip to module rect
                cgContext.clip(to: rect)

                if module.isRotated {
                    // Rotate 180° around module center
                    let cx = rect.midX
                    let cy = rect.midY
                    cgContext.translateBy(x: cx, y: cy)
                    cgContext.rotate(by: .pi)
                    cgContext.translateBy(x: -cx, y: -cy)
                }

                module.draw(in: rect, context: cgContext)
                cgContext.restoreGState()
            }

            // Draw fold marks
            drawFoldMarks(in: cgContext)

            // Draw grid lines (light gray guidelines)
            drawGridLines(in: cgContext)

            // Page 2: Map (if enabled)
            if let mapModule {
                pdfContext.beginPage()
                let mapRect = CGRect(
                    x: PDFLayout.margin,
                    y: PDFLayout.margin,
                    width: PDFLayout.pageWidth - PDFLayout.margin * 2,
                    height: PDFLayout.pageHeight - PDFLayout.margin * 2
                )
                let ctx = pdfContext.cgContext
                ctx.saveGState()
                if mapModule.isRotated {
                    let cx = mapRect.midX
                    let cy = mapRect.midY
                    ctx.translateBy(x: cx, y: cy)
                    ctx.rotate(by: .pi)
                    ctx.translateBy(x: -cx, y: -cy)
                }
                mapModule.draw(in: mapRect, context: ctx)
                ctx.restoreGState()
            }

            // Page 3: Contactless card slot (if enabled)
            if appState.isContactlessEnabled {
                pdfContext.beginPage()
                drawContactlessSlot(in: pdfContext.cgContext)
            }
        }

        return data
    }

    // MARK: - Module List

    private func buildModuleList() -> [PDFModule] {
        var modules: [PDFModule] = []

        // Slot 0: Front cover (always)
        modules.append(FrontModule(userName: appState.userName))

        // Slots 1-7: Enabled modules fill in order, remaining get placeholders
        var contentModules: [PDFModule] = []

        if appState.isCalendarEnabled {
            contentModules.append(CalendarModule(calendarIDs: appState.selectedCalendarIDs))
        }
        if appState.isContactsEnabled {
            contentModules.append(ContactsModule(contacts: appState.selectedContacts))
        }
        if appState.isWeatherEnabled {
            contentModules.append(WeatherModule())
        }
        if appState.isTasksEnabled {
            contentModules.append(TasksModule(reminderListIDs: appState.selectedReminderListIDs))
        }
        if appState.isPhotosEnabled, let photo = appState.selectedPhoto {
            contentModules.append(PhotoModule(image: photo))
        }
        if appState.isNotesEnabled {
            contentModules.append(NotesModule())
        }
        if appState.isPaperAppEnabled, let paperApp = appState.selectedPaperApp {
            contentModules.append(PaperAppModule(type: paperApp))
        }

        modules.append(contentsOf: contentModules)

        // Fill remaining slots with placeholders
        while modules.count < PDFLayout.modulesPerPage {
            modules.append(PlaceholderModule())
        }

        // Trim to 8 if somehow more
        return Array(modules.prefix(PDFLayout.modulesPerPage))
    }

    // MARK: - Fold Marks

    private func drawFoldMarks(in context: CGContext) {
        context.saveGState()
        context.setFillColor(UIColor.black.cgColor)

        let size = PDFLayout.foldMarkSize

        // Vertical fold marks (at column boundaries, top and bottom edges)
        for x in PDFLayout.verticalFoldPositions {
            // Top edge
            context.fill(CGRect(x: x - size / 2, y: 0, width: size, height: size))
            // Bottom edge
            context.fill(CGRect(x: x - size / 2, y: PDFLayout.pageHeight - size, width: size, height: size))
        }

        // Horizontal fold mark (at row boundary, left and right edges)
        let y = PDFLayout.horizontalFoldPosition
        context.fill(CGRect(x: 0, y: y - size / 2, width: size, height: size))
        context.fill(CGRect(x: PDFLayout.pageWidth - size, y: y - size / 2, width: size, height: size))

        context.restoreGState()
    }

    // MARK: - Grid Lines

    private func drawGridLines(in context: CGContext) {
        context.saveGState()
        context.setStrokeColor(UIColor.lightGray.withAlphaComponent(0.3).cgColor)
        context.setLineWidth(0.25)

        // Vertical lines
        for x in PDFLayout.verticalFoldPositions {
            context.move(to: CGPoint(x: x, y: PDFLayout.margin))
            context.addLine(to: CGPoint(x: x, y: PDFLayout.pageHeight - PDFLayout.margin))
            context.strokePath()
        }

        // Horizontal line
        let y = PDFLayout.horizontalFoldPosition
        context.move(to: CGPoint(x: PDFLayout.margin, y: y))
        context.addLine(to: CGPoint(x: PDFLayout.pageWidth - PDFLayout.margin, y: y))
        context.strokePath()

        context.restoreGState()
    }

    // MARK: - Contactless Card Slot

    private func drawContactlessSlot(in context: CGContext) {
        context.saveGState()

        let slotRect = CGRect(
            x: PDFLayout.pageWidth / 2 - 130,
            y: PDFLayout.pageHeight / 2 - 80,
            width: 260,
            height: 160
        )

        // Dashed border
        context.setStrokeColor(UIColor.darkGray.cgColor)
        context.setLineWidth(1.0)
        context.setLineDash(phase: 0, lengths: [6, 4])
        context.stroke(slotRect)

        // Label
        let label = "Cut along dashed lines.\nInsert your contactless card here."
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.captionFontSize),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: paragraphStyle
        ]
        let textRect = CGRect(
            x: slotRect.minX + 20,
            y: slotRect.maxY + 10,
            width: slotRect.width - 40,
            height: 30
        )
        (label as NSString).draw(in: textRect, withAttributes: attributes)

        context.restoreGState()
    }
}
