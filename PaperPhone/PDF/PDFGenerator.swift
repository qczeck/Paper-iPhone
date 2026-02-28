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

        // Setup data for all modules concurrently
        // Each setupData() checks its own permissions and bails early if unavailable
        await withTaskGroup(of: Void.self) { group in
            for module in modules {
                group.addTask { await module.setupData() }
            }
            if let mapModule {
                group.addTask { await mapModule.setupData() }
            }
        }

        // Render PDF on main thread (required for UIKit drawing)
        let data = await MainActor.run {
            let renderer = UIGraphicsPDFRenderer(bounds: PDFLayout.pageRect)
            return renderer.pdfData { pdfContext in
                // Page 1: Module grid
                pdfContext.beginPage()
                let cgContext = pdfContext.cgContext

                for (index, module) in modules.enumerated() {
                    let rect = PDFLayout.contentRect(at: index)
                    cgContext.saveGState()
                    cgContext.clip(to: rect)

                    if module.isRotated {
                        let cx = rect.midX
                        let cy = rect.midY
                        cgContext.translateBy(x: cx, y: cy)
                        cgContext.rotate(by: .pi)
                        cgContext.translateBy(x: -cx, y: -cy)
                    }

                    module.draw(in: rect, context: cgContext)
                    cgContext.restoreGState()
                }

                drawFoldMarks(in: cgContext)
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
                if self.appState.isContactlessEnabled {
                    pdfContext.beginPage()
                    self.drawContactlessSlot(in: pdfContext.cgContext)
                }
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
        if appState.isCalendarEnabled {
            modules.append(CalendarModule(calendarIDs: appState.selectedCalendarIDs))
        }
        if appState.isContactsEnabled {
            modules.append(ContactsModule(contacts: appState.selectedContacts))
        }
        if appState.isWeatherEnabled {
            modules.append(WeatherModule(location: appState.locationService.currentLocation))
        }
        if appState.isTasksEnabled {
            modules.append(TasksModule(reminderListIDs: appState.selectedReminderListIDs))
        }
        if appState.isPhotosEnabled, let photo = appState.selectedPhoto {
            modules.append(PhotoModule(image: photo))
        }
        if appState.isNotesEnabled {
            modules.append(NotesModule())
        }
        if appState.isPaperAppEnabled, let paperApp = appState.selectedPaperApp {
            modules.append(PaperAppModule(type: paperApp))
        }

        // Fill remaining slots with placeholders
        while modules.count < PDFLayout.modulesPerPage {
            modules.append(PlaceholderModule())
        }

        return Array(modules.prefix(PDFLayout.modulesPerPage))
    }

    // MARK: - Fold Marks

    private func drawFoldMarks(in context: CGContext) {
        context.saveGState()
        context.setFillColor(UIColor.black.cgColor)

        let size = PDFLayout.foldMarkSize

        for x in PDFLayout.verticalFoldPositions {
            context.fill(CGRect(x: x - size / 2, y: 0, width: size, height: size))
            context.fill(CGRect(x: x - size / 2, y: PDFLayout.pageHeight - size, width: size, height: size))
        }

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

        for x in PDFLayout.verticalFoldPositions {
            context.move(to: CGPoint(x: x, y: PDFLayout.margin))
            context.addLine(to: CGPoint(x: x, y: PDFLayout.pageHeight - PDFLayout.margin))
            context.strokePath()
        }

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

        context.setStrokeColor(UIColor.darkGray.cgColor)
        context.setLineWidth(1.0)
        context.setLineDash(phase: 0, lengths: [6, 4])
        context.stroke(slotRect)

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
