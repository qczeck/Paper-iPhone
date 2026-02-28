import UIKit

struct PlaceholderModule: PDFModule {
    let isRotated = false

    func draw(in rect: CGRect, context: CGContext) {
        // Draw dot grid pattern
        context.saveGState()
        context.setFillColor(UIColor.lightGray.withAlphaComponent(0.3).cgColor)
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
