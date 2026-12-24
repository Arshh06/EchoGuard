import AVFoundation
import ImageIO
import SwiftUI
import UIKit
import Vision

enum QRInspection {
    static func assess(_ raw: String) -> ScanLink {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.utf16.count <= 8192 else {
            return ScanLink(text: String(text.prefix(256)), host: nil, findings: ["The payload exceeds the inspection limit."])
        }
        let input = text.lowercased().hasPrefix("www.") ? "https://" + text : text
        guard let url = URL(string: input), let scheme = url.scheme?.lowercased() else {
            return ScanLink(text: text, host: nil, findings: ["This payload is not a complete web address."])
        }
        guard ["https", "http"].contains(scheme), let host = url.host(), !host.isEmpty else {
            return ScanLink(text: text, host: nil, findings: ["This payload lacks a web destination or uses a non-web scheme."])
        }
        let baseline = ScanURLStructure.inspect(text, detectedURL: url)
        var findings = baseline.findings
        let labels = host.lowercased().split(separator: ".")
        let brands: Set<Substring> = ["paypal", "google", "apple", "microsoft", "amazon"]
        if labels.count >= 3, labels.dropLast(2).contains(where: { brands.contains($0) }),
           !brands.contains(labels[labels.count - 2]) {
            findings.append("A familiar brand appears in a subdomain. Compare the entire hostname with an independently verified address.")
        }
        if labels.count > 5 { findings.append("Many subdomains can make a hostname difficult to read.") }
        return ScanLink(text: text, host: host, findings: findings)
    }
}

actor QRPhotoReader {
    func read(_ data: Data) throws -> [String] {
        try Task.checkCancellation()
        let request = VNDetectBarcodesRequest()
        request.symbologies = [.qr]
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 2800
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw ScanInputError.unsupported
        }
        try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        try Task.checkCancellation()
        return Array(Set((request.results ?? []).compactMap(\.payloadStringValue))).sorted()
    }
}

final class QRPreviewSurface: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var preview: AVCaptureVideoPreviewLayer? { layer as? AVCaptureVideoPreviewLayer }
    private let highlight = CAShapeLayer()
    var detectedRegion: CGRect? { didSet { setNeedsLayout() } }

    override func layoutSubviews() {
        super.layoutSubviews()
        if highlight.superlayer == nil { layer.addSublayer(highlight) }
        highlight.frame = bounds
        highlight.fillColor = nil
        highlight.strokeColor = UIColor(CyberTheme.qr).cgColor
        highlight.lineWidth = 3
        if let region = detectedRegion, let preview {
            let rect = preview.layerRectConverted(fromMetadataOutputRect: region)
            highlight.path = UIBezierPath(roundedRect: rect, cornerRadius: 6).cgPath
        } else {
            highlight.path = nil
        }
    }
}

final class QRCameraDriver: NSObject, AVCaptureMetadataOutputObjectsDelegate, @unchecked Sendable {
    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "EchoGuard.QRCamera")
    private var device: AVCaptureDevice?
    private var configured = false
    private var delivered = false
    var onScan: (@Sendable (String, CGRect) -> Void)?
    var onStatus: (@Sendable (Bool, Bool) -> Void)?

    func start() {
        queue.async { [self] in
            if !configured {
                guard let camera = AVCaptureDevice.default(for: .video),
                      let input = try? AVCaptureDeviceInput(device: camera) else {
                    onStatus?(false, false)
                    return
                }
                let output = AVCaptureMetadataOutput()
                guard session.canAddInput(input), session.canAddOutput(output) else {
                    onStatus?(false, false)
                    return
                }
                session.beginConfiguration()
                session.addInput(input)
                session.addOutput(output)
                guard output.availableMetadataObjectTypes.contains(.qr) else {
                    session.removeInput(input)
                    session.removeOutput(output)
                    session.commitConfiguration()
                    onStatus?(false, false)
                    return
                }
                output.setMetadataObjectsDelegate(self, queue: queue)
                output.metadataObjectTypes = [.qr]
                session.commitConfiguration()
                device = camera
                configured = true
            }
            delivered = false
            if !session.isRunning { session.startRunning() }
            onStatus?(session.isRunning, device?.hasTorch == true)
        }
    }

    func stop() {
        queue.async { [self] in
            delivered = true
            setTorch(false)
            if session.isRunning { session.stopRunning() }
        }
    }

    func torch(_ enabled: Bool) {
        queue.async { [self] in setTorch(enabled) }
    }

    private func setTorch(_ enabled: Bool) {
        guard let device, device.hasTorch else { return }
        do { try device.lockForConfiguration() } catch { return }
        defer { device.unlockForConfiguration() }
        if enabled { try? device.setTorchModeOn(level: 0.5) } else { device.torchMode = .off }
    }

    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject],
                        from connection: AVCaptureConnection) {
        guard !delivered, let code = objects.compactMap({ $0 as? AVMetadataMachineReadableCodeObject }).first,
              let text = code.stringValue else { return }
        delivered = true
        onScan?(text, code.bounds)
    }
}

struct QRPreview: UIViewRepresentable {
    let driver: QRCameraDriver
    let detectedRegion: CGRect?
    func makeUIView(context: Context) -> QRPreviewSurface {
        let view = QRPreviewSurface()
        view.preview?.session = driver.session
        view.preview?.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ view: QRPreviewSurface, context: Context) {
        view.detectedRegion = detectedRegion
    }
}
