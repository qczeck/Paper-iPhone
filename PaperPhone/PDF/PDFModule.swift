import UIKit

/// Protocol that all PDF content modules must implement.
protocol PDFModule {
    /// Draw the module content into the given rect within the PDF context.
    func draw(in rect: CGRect, context: CGContext)

    /// Whether this module should be rotated 180° for correct reading when folded.
    var isRotated: Bool { get }

    /// Asynchronously prepare data before drawing.
    func setupData() async
}

extension PDFModule {
    var isRotated: Bool { false }
    func setupData() async {}
}
