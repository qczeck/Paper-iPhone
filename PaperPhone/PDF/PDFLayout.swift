import UIKit

/// Layout constants for the Paper Phone PDF.
/// Based on A4 landscape at 72 DPI (standard PDF points).
enum PDFLayout {
    // A4 in points (72 DPI): 841.89 x 595.28
    static let pageWidth: CGFloat = 841.89
    static let pageHeight: CGFloat = 595.28
    static let pageSize = CGSize(width: pageWidth, height: pageHeight)
    static let pageRect = CGRect(origin: .zero, size: pageSize)

    // Grid: 4 columns x 2 rows
    static let columns = 4
    static let rows = 2
    static let modulesPerPage = columns * rows

    // Margins
    static let margin: CGFloat = 20

    // Module cell dimensions (calculated to fill page)
    static let cellWidth: CGFloat = (pageWidth - margin * 2) / CGFloat(columns)   // ~200.47
    static let cellHeight: CGFloat = (pageHeight - margin * 2) / CGFloat(rows)    // ~277.64

    /// Returns the rect for module at the given index (0-7) on Page 1.
    static func moduleRect(at index: Int) -> CGRect {
        let col = index % columns
        let row = index / columns
        let x = margin + CGFloat(col) * cellWidth
        let y = margin + CGFloat(row) * cellHeight
        return CGRect(x: x, y: y, width: cellWidth, height: cellHeight)
    }

    /// Inset rect for actual content drawing within a module cell.
    static func contentRect(at index: Int) -> CGRect {
        moduleRect(at: index).insetBy(dx: 8, dy: 8)
    }

    // Fold marks
    static let foldMarkSize: CGFloat = 5

    static var verticalFoldPositions: [CGFloat] {
        (1..<columns).map { margin + CGFloat($0) * cellWidth }
    }

    static var horizontalFoldPosition: CGFloat {
        margin + cellHeight
    }

    // Fonts
    static let titleFontSize: CGFloat = 11
    static let bodyFontSize: CGFloat = 9
    static let captionFontSize: CGFloat = 7
    static let headerFontSize: CGFloat = 14

    // Dot grid
    static let dotSpacing: CGFloat = 12
    static let dotRadius: CGFloat = 0.8
}
