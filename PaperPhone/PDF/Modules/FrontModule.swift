import UIKit

struct FrontModule: PDFModule {
    let userName: String
    let isRotated = false

    func draw(in rect: CGRect, context: CGContext) {
        let title = "\(userName.uppercased())'S\nPHONE"
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.headerFontSize, weight: .bold),
            .foregroundColor: UIColor.black,
            .paragraphStyle: centeredParagraph()
        ]
        let titleSize = (title as NSString).boundingRect(
            with: CGSize(width: rect.width - 16, height: .greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            attributes: titleAttributes,
            context: nil
        )
        let titleRect = CGRect(
            x: rect.minX + 8,
            y: rect.midY - titleSize.height - 10,
            width: rect.width - 16,
            height: titleSize.height
        )
        (title as NSString).draw(in: titleRect, withAttributes: titleAttributes)

        // Date
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        let dateString = formatter.string(from: Date())
        let dateAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.captionFontSize),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: centeredParagraph()
        ]
        let dateRect = CGRect(
            x: rect.minX + 8,
            y: titleRect.maxY + 8,
            width: rect.width - 16,
            height: 20
        )
        (dateString as NSString).draw(in: dateRect, withAttributes: dateAttributes)
    }

    private func centeredParagraph() -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        return style
    }
}
