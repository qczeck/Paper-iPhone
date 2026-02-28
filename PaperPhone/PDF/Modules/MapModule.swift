import UIKit
import MapKit

final class MapModule: PDFModule {
    let originText: String
    let destinationText: String
    let isRotated = true

    private var snapshotImage: UIImage?
    private var originName: String = ""
    private var destinationName: String = ""
    private var distanceText: String = ""
    private var durationText: String = ""

    init(originText: String, destinationText: String) {
        self.originText = originText
        self.destinationText = destinationText
    }

    func draw(in rect: CGRect, context: CGContext) {
        var y = rect.minY

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.titleFontSize, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        ("DIRECTIONS" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: titleAttrs)
        y += PDFLayout.titleFontSize + 8

        // Route labels
        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.captionFontSize),
            .foregroundColor: UIColor.darkGray
        ]
        let routeAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize, weight: .medium),
            .foregroundColor: UIColor.black
        ]

        ("A: " as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: labelAttrs)
        (originName as NSString).draw(at: CGPoint(x: rect.minX + 14, y: y), withAttributes: routeAttrs)
        y += PDFLayout.bodyFontSize + 4

        ("B: " as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: labelAttrs)
        (destinationName as NSString).draw(at: CGPoint(x: rect.minX + 14, y: y), withAttributes: routeAttrs)
        y += PDFLayout.bodyFontSize + 4

        if !distanceText.isEmpty {
            let infoText = "\(distanceText) · \(durationText)"
            (infoText as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: labelAttrs)
            y += PDFLayout.captionFontSize + 8
        } else {
            y += 8
        }

        // Map snapshot
        if let image = snapshotImage {
            let mapRect = CGRect(x: rect.minX, y: y, width: rect.width, height: rect.maxY - y)
            // Draw grayscale
            context.saveGState()
            context.clip(to: mapRect)

            // Convert to grayscale
            if let ciImage = CIImage(image: image),
               let grayscaleFilter = CIFilter(name: "CIPhotoEffectMono") {
                grayscaleFilter.setValue(ciImage, forKey: kCIInputImageKey)
                let ciContext = CIContext()
                if let outputImage = grayscaleFilter.outputImage,
                   let cgImage = ciContext.createCGImage(outputImage, from: ciImage.extent) {
                    let grayImage = UIImage(cgImage: cgImage)
                    grayImage.draw(in: mapRect)
                }
            }
            context.restoreGState()
        } else {
            // No map available — draw placeholder
            let emptyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: PDFLayout.bodyFontSize),
                .foregroundColor: UIColor.gray
            ]
            ("Map unavailable" as NSString).draw(at: CGPoint(x: rect.minX, y: y), withAttributes: emptyAttrs)

            // Dot grid for the rest
            drawDotGrid(in: CGRect(x: rect.minX, y: y + 20, width: rect.width, height: rect.maxY - y - 20), context: context)
        }
    }

    func setupData() async {
        originName = originText
        destinationName = destinationText

        guard !originText.isEmpty, !destinationText.isEmpty else { return }

        // Geocode both locations
        let geocoder = CLGeocoder()

        async let originPlacemark = geocoder.geocodeAddressString(originText)
        async let destPlacemark = geocoder.geocodeAddressString(destinationText)

        guard let originLocation = try? await originPlacemark.first?.location,
              let destLocation = try? await destPlacemark.first?.location else {
            return
        }

        // Calculate route
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: originLocation.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destLocation.coordinate))
        request.transportType = .automobile

        if let response = try? await MKDirections(request: request).calculate(),
           let route = response.routes.first {
            let formatter = MKDistanceFormatter()
            distanceText = formatter.string(fromDistance: route.distance)

            let minutes = Int(route.expectedTravelTime / 60)
            if minutes >= 60 {
                durationText = "\(minutes / 60)h \(minutes % 60)min"
            } else {
                durationText = "\(minutes) min"
            }

            // Generate map snapshot
            let options = MKMapSnapshotter.Options()
            options.region = route.polyline.boundingMapRect.region
            options.size = CGSize(width: 600, height: 400)
            options.showsBuildings = false

            if let snapshot = try? await MKMapSnapshotter(options: options).start() {
                // Draw route on snapshot
                UIGraphicsBeginImageContextWithOptions(snapshot.image.size, true, snapshot.image.scale)
                snapshot.image.draw(at: .zero)

                if let ctx = UIGraphicsGetCurrentContext() {
                    ctx.setStrokeColor(UIColor.black.cgColor)
                    ctx.setLineWidth(3)
                    ctx.setLineCap(.round)

                    let points = route.polyline.points()
                    for i in 0..<route.polyline.pointCount {
                        let point = snapshot.point(for: points[i].coordinate)
                        if i == 0 {
                            ctx.move(to: point)
                        } else {
                            ctx.addLine(to: point)
                        }
                    }
                    ctx.strokePath()

                    // Origin marker
                    let originPoint = snapshot.point(for: originLocation.coordinate)
                    drawMarker(at: originPoint, label: "A", context: ctx)

                    // Destination marker
                    let destPoint = snapshot.point(for: destLocation.coordinate)
                    drawMarker(at: destPoint, label: "B", context: ctx)
                }

                snapshotImage = UIGraphicsGetImageFromCurrentImageContext()
                UIGraphicsEndImageContext()
            }
        }
    }

    private func drawMarker(at point: CGPoint, label: String, context: CGContext) {
        let radius: CGFloat = 12
        context.saveGState()
        context.setFillColor(UIColor.black.cgColor)
        context.fillEllipse(in: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        let size = (label as NSString).size(withAttributes: attrs)
        (label as NSString).draw(at: CGPoint(x: point.x - size.width / 2, y: point.y - size.height / 2), withAttributes: attrs)
        context.restoreGState()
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

private extension MKMapRect {
    var region: MKCoordinateRegion {
        MKCoordinateRegion(self)
    }
}
