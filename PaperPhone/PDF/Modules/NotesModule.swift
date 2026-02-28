import UIKit

struct NotesModule: PDFModule {
    let isRotated = false

    func draw(in rect: CGRect, context: CGContext) {
        var y = rect.minY

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.titleFontSize, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        ("NOTES" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: titleAttrs)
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

        // Dot grid
        drawDotGrid(in: CGRect(x: rect.minX, y: y, width: rect.width, height: rect.maxY - y), context: context)
    }

    private func drawDotGrid(in rect: CGRect, context: CGContext) {
        context.saveGState()
        context.setFillColor(UIColor.lightGray.withAlphaComponent(0.4).cgColor)
        var x = rect.minX
        while x < rect.maxX {
            var y = rect.minY
            while y < rect.maxY {
                context.fillEllipse(in: CGRect(x: x, y: y, width: PDFLayout.dotRadius * 2, height: PDFLayout.dotRadius * 2))
                y += PDFLayout.dotSpacing
            }
            x += PDFLayout.dotSpacing
        }
        context.restoreGState()
    }
}
