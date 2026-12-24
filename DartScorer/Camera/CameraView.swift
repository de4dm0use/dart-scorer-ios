import SwiftUI
import AVFoundation

struct CameraView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var camera = CameraController()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                if camera.permissionDenied {
                    ContentUnavailableView("Camera access needed", systemImage: "camera.fill", description: Text("Allow camera access in Settings to use live scoring."))
                } else if camera.isConfigured {
                    CameraPreview(session: camera.session)
                        .ignoresSafeArea()
                } else {
                    ProgressView("Starting camera…")
                        .tint(.white)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    Text("LIVE CAMERA").font(.caption.bold()).tracking(2)
                }
            }
            .task { await camera.start() }
            .onDisappear { camera.stop() }
        }
        .preferredColorScheme(.dark)
    }
}

@MainActor
final class CameraController: ObservableObject {
    @Published var isConfigured = false
    @Published var permissionDenied = false
    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "dartscorer.camera")

    func start() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: configure()
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            if granted { configure() } else { permissionDenied = true }
        default: permissionDenied = true
        }
    }

    private func configure() {
        queue.async { [weak self] in
            guard let self else { return }
            self.session.beginConfiguration()
            self.session.sessionPreset = .high
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device),
                  self.session.canAddInput(input) else {
                self.session.commitConfiguration()
                return
            }
            self.session.addInput(input)
            self.session.commitConfiguration()
            self.session.startRunning()
            Task { @MainActor in self.isConfigured = true }
        }
    }

    func stop() {
        queue.async { [session] in if session.isRunning { session.stopRunning() } }
    }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}
}

final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var videoPreviewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}
