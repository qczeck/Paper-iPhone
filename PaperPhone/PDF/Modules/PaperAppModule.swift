import UIKit

struct PaperAppModule: PDFModule {
    let type: PaperAppType
    let isRotated = false

    func draw(in rect: CGRect, context: CGContext) {
        // Try to load paper app artwork from assets
        if let image = UIImage(named: type.assetName) {
            let scale = min(rect.width / image.size.width, rect.height / image.size.height)
            let drawWidth = image.size.width * scale
            let drawHeight = image.size.height * scale
            let drawRect = CGRect(
                x: rect.midX - drawWidth / 2,
                y: rect.midY - drawHeight / 2,
                width: drawWidth,
                height: drawHeight
            )
            image.draw(in: drawRect)
        } else {
            // Fallback: draw title and description
            var y = rect.minY

            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: PDFLayout.titleFontSize, weight: .semibold),
                .foregroundColor: UIColor.black
            ]
            (type.rawValue.uppercased() as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: titleAttrs)
            y += PDFLayout.titleFontSize + 8

            context.saveGState()
            context.setStrokeColor(UIColor.black.cgColor)
            context.setLineWidth(0.5)
            context.move(to: CGPoint(x: rect.minX, y: y))
            context.addLine(to: CGPoint(x: rect.maxX, y: y))
            context.strokePath()
            context.restoreGState()
            y += 8

            let descAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
                .foregroundColor: UIColor.darkGray
            ]
            let descRect = CGRect(x: rect.minX, y: y, width: rect.width, height: rect.height - (y - rect.minY))
            (type.description as NSString).draw(in: descRect, withAttributes: descAttrs)
        }
    }
}
