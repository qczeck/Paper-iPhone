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

        // Geocode locations sequentially — CLGeocoder can't handle concurrent requests
        let originGeocoder = CLGeocoder()
        let destGeocoder = CLGeocoder()

        guard let originLocation = try? await originGeocoder.geocodeAddressString(originText).first?.location,
              let destLocation = try? await destGeocoder.geocodeAddressString(destinationText).first?.location else {
            return
        }

        // Calculate route
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: originLocation.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destLocation.coordinate))
        request.transportType = .automobile

        guard let response = try? await MKDirections(request: request).calculate(),
              let route = response.routes.first else {
            return
        }

        let formatter = MKDistanceFormatter()
        distanceText = formatter.string(fromDistance: route.distance)

        let minutes = Int(route.expectedTravelTime / 60)
        if minutes >= 60 {
            durationText = "\(minutes / 60)h \(minutes % 60)min"
        } else {
            durationText = "\(minutes) min"
        }

        // Generate map snapshot with a padded region around the route
        let options = MKMapSnapshotter.Options()
        let boundingRect = route.polyline.boundingMapRect
        // Pad the region by 20% on each side for context
        let paddedRect = boundingRect.insetBy(dx: -boundingRect.size.width * 0.2, dy: -boundingRect.size.height * 0.2)
        options.region = MKCoordinateRegion(paddedRect)
        options.size = CGSize(width: 600, height: 400)
        options.showsBuildings = false
        options.traitCollection = UITraitCollection(userInterfaceStyle: .light)

        let snapshotter = MKMapSnapshotter(options: options)
        let snapshot: MKMapSnapshotter.Snapshot
        do {
            snapshot = try await snapshotter.start()
        } catch {
            print("Map snapshot failed: \(error)")
            return
        }

        // Draw route overlay on snapshot (must be on main thread for UIKit drawing)
        snapshotImage = await MainActor.run {
            UIGraphicsBeginImageContextWithOptions(snapshot.image.size, true, snapshot.image.scale)
            defer { UIGraphicsEndImageContext() }

            snapshot.image.draw(at: .zero)

            guard let ctx = UIGraphicsGetCurrentContext() else { return nil as UIImage? }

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

            return UIGraphicsGetImageFromCurrentImageContext()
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

