import UIKit

struct PhotoModule: PDFModule {
    let image: UIImage
    let isRotated = false

    func draw(in rect: CGRect, context: CGContext) {
        // Convert to grayscale
        guard let ciImage = CIImage(image: image),
              let filter = CIFilter(name: "CIPhotoEffectMono") else {
            drawPlaceholder(in: rect, context: context)
            return
        }
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        let ciContext = CIContext()
        guard let outputImage = filter.outputImage,
              let cgImage = ciContext.createCGImage(outputImage, from: ciImage.extent) else {
            drawPlaceholder(in: rect, context: context)
            return
        }

        let grayImage = UIImage(cgImage: cgImage)

        // Calculate aspect-fit rect
        let imageSize = grayImage.size
        let scale = min(rect.width / imageSize.width, rect.height / imageSize.height)
        let drawWidth = imageSize.width * scale
        let drawHeight = imageSize.height * scale
        let drawRect = CGRect(
            x: rect.midX - drawWidth / 2,
            y: rect.midY - drawHeight / 2,
            width: drawWidth,
            height: drawHeight
        )

        grayImage.draw(in: drawRect)
    }

    private func drawPlaceholder(in rect: CGRect, context: CGContext) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
            .foregroundColor: UIColor.gray
        ]
        ("Photo" as NSString).draw(at: CGPoint(x: rect.minX, y: rect.minY), withAttributes: attrs)
    }
}
