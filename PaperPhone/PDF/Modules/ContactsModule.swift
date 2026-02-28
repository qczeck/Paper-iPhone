import UIKit

struct ContactsModule: PDFModule {
    let contacts: [ContactItem]
    let isRotated = true

    func draw(in rect: CGRect, context: CGContext) {
        var y = rect.minY

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.titleFontSize, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        ("CONTACTS" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: titleAttrs)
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

        // Contact list
        let nameAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize, weight: .medium),
            .foregroundColor: UIColor.black
        ]
        let phoneAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.captionFontSize),
            .foregroundColor: UIColor.darkGray
        ]

        for contact in contacts {
            guard y + 20 < rect.maxY else { break }

            (contact.fullName as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: nameAttrs)
            y += PDFLayout.bodyFontSize + 2

            (contact.phoneNumber as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: phoneAttrs)
            y += PDFLayout.captionFontSize + 8
        }

        if contacts.isEmpty {
            let emptyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
                .foregroundColor: UIColor.gray
            ]
            ("No contacts selected" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: emptyAttrs)
        }
    }
}
