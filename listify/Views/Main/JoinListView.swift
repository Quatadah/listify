//
//  JoinListView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI
import AVFoundation
import Combine

struct JoinListView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var listService = ListService.shared
    @ObservedObject private var authService = AuthService.shared
    @State private var shareCode = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showCamera = false
    @State private var showCameraPermissionAlert = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 60))
                        .foregroundColor(AppColors.primaryAccent)
                    
                    Text("Join a List")
                        .font(AppTheme.title1)
                    
                    Text("Scan a QR code or enter a share code")
                        .font(AppTheme.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                // QR Scanner Button
                Button(action: {
                    checkCameraPermission()
                }) {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("Scan QR Code")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .padding(.horizontal, AppTheme.standardPadding)
                
                // Divider
                HStack {
                    Rectangle()
                        .fill(AppColors.secondaryAccent)
                        .frame(height: 1)
                    
                    Text("or")
                        .font(AppTheme.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Rectangle()
                        .fill(AppColors.secondaryAccent)
                        .frame(height: 1)
                }
                .padding(.horizontal, AppTheme.standardPadding)
                
                // Share Code Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Enter Share Code")
                        .font(AppTheme.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    TextField("Paste share code here", text: $shareCode)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .onChange(of: shareCode) { oldValue, newValue in
                            // Automatically parse if full URL is pasted
                            if newValue.contains(Constants.shareableLinkBase) {
                                if let parsedCode = QRCodeService.shared.parseShareCode(from: newValue) {
                                    shareCode = parsedCode
                                }
                            }
                        }
                }
                .padding(.horizontal, AppTheme.standardPadding)
                
                // Join Button
                Button(action: {
                    joinList()
                }) {
                    Text("Join List")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(shareCode.isEmpty)
                .padding(.horizontal, AppTheme.standardPadding)
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(AppColors.primaryAccent)
                }
            }
            .sheet(isPresented: $showCamera) {
                QRCodeScannerView { code in
                    if let parsedCode = QRCodeService.shared.parseShareCode(from: code) {
                        shareCode = parsedCode
                        showCamera = false
                        joinList()
                    }
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .alert("Camera Permission Required", isPresented: $showCameraPermissionAlert) {
                Button("Settings") {
                    if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsUrl)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Camera access is required to scan QR codes. Please enable it in Settings.")
            }
        }
    }
    
    private func checkCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            showCamera = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        showCamera = true
                    } else {
                        showCameraPermissionAlert = true
                    }
                }
            }
        case .denied, .restricted:
            showCameraPermissionAlert = true
        @unknown default:
            showCameraPermissionAlert = true
        }
    }
    
    private func joinList() {
        guard let userId = authService.currentUser?.id else {
            errorMessage = "Please sign in to join a list"
            showError = true
            return
        }
        
        guard !shareCode.isEmpty else {
            errorMessage = "Please enter a share code"
            showError = true
            return
        }
        
        // Parse share code if full URL was pasted
        var codeToUse = shareCode.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Remove any extra whitespace or newlines
        codeToUse = codeToUse.replacingOccurrences(of: " ", with: "")
        codeToUse = codeToUse.replacingOccurrences(of: "\n", with: "")
        
        if codeToUse.contains(Constants.shareableLinkBase) {
            if let parsed = QRCodeService.shared.parseShareCode(from: codeToUse) {
                codeToUse = parsed.trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                errorMessage = "Invalid share code format"
                showError = true
                return
            }
        }
        
        // Validate UUID format
        guard UUID(uuidString: codeToUse) != nil else {
            errorMessage = "Invalid share code format. Please check the code and try again."
            showError = true
            return
        }
        
        Task {
            #if canImport(Supabase)
            if Constants.useSupabase {
                do {
                    if let _ = try await listService.joinListAsync(shareCode: codeToUse, userId: userId) {
                        await MainActor.run {
                            dismiss()
                        }
                    } else {
                        await MainActor.run {
                            errorMessage = "Invalid share code or list not found"
                            showError = true
                        }
                    }
                } catch {
                    await MainActor.run {
                        errorMessage = "Failed to join list: \(error.localizedDescription)"
                        showError = true
                    }
                }
                return
            }
            #endif
            if listService.joinList(shareCode: codeToUse, userId: userId) != nil {
                await MainActor.run {
                    dismiss()
                }
            } else {
                await MainActor.run {
                    errorMessage = "Invalid share code or list not found"
                    showError = true
                }
            }
        }
    }
}

// Real QR Code Scanner using AVFoundation
class QRCodeScannerViewController: UIViewController {
    var captureSession: AVCaptureSession!
    var previewLayer: AVCaptureVideoPreviewLayer!
    var onCodeScanned: ((String) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor.black
        
        // Setup capture session
        captureSession = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            showError(message: "Camera not available")
            return
        }
        
        // Check camera authorization
        let authStatus = AVCaptureDevice.authorizationStatus(for: .video)
        guard authStatus == .authorized else {
            showError(message: "Camera permission not granted")
            return
        }
        
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            showError(message: "Failed to initialize camera: \(error.localizedDescription)")
            return
        }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        } else {
            showError(message: "Cannot add video input to capture session")
            return
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)
            
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            showError(message: "Cannot add metadata output to capture session")
            return
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        // Add a cancel button
        let cancelButton = UIButton(type: .system)
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(.white, for: .normal)
        cancelButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        cancelButton.layer.cornerRadius = 8
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        view.addSubview(cancelButton)
        
        NSLayoutConstraint.activate([
            cancelButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            cancelButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            cancelButton.widthAnchor.constraint(equalToConstant: 80),
            cancelButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        // Add scanning frame overlay
        let overlayView = QRCodeScannerOverlayView()
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(overlayView)
        
        NSLayoutConstraint.activate([
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if captureSession?.isRunning == false {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.startRunning()
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if captureSession?.isRunning == true {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.stopRunning()
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.layer.bounds
    }
    
    @objc func cancelTapped() {
        dismiss(animated: true)
    }
    
    func found(code: String) {
        // Stop scanning
        if captureSession?.isRunning == true {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.stopRunning()
            }
        }
        
        // Provide haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Call the completion handler
        onCodeScanned?(code)
        
        // Dismiss after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.dismiss(animated: true)
        }
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func showError(message: String) {
        DispatchQueue.main.async { [weak self] in
            let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                self?.dismiss(animated: true)
            })
            self?.present(alert, animated: true)
        }
    }
}

extension QRCodeScannerViewController: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        captureSession.stopRunning()
        
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            
            found(code: stringValue)
        }
    }
}

// Overlay view to show scanning frame
class QRCodeScannerOverlayView: UIView {
    private var instructionLabel: UILabel?
    private var scanningRect: CGRect {
        let rect = bounds
        let size = rect.width * 0.7
        let x = rect.width * 0.15
        let y = rect.height * 0.3
        return CGRect(x: x, y: y, width: size, height: size)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        setupInstructionLabel()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupInstructionLabel() {
        let label = UILabel()
        label.text = "Position QR code within the frame"
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: self.topAnchor, constant: scanningRect.maxY + 30),
            label.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -20)
        ])
        
        instructionLabel = label
    }
    
    override func draw(_ rect: CGRect) {
        let scanningRect = self.scanningRect
        
        // Draw semi-transparent overlay with clear center
        let path = UIBezierPath(rect: rect)
        let clearPath = UIBezierPath(rect: scanningRect)
        path.append(clearPath.reversing())
        
        UIColor.black.withAlphaComponent(0.6).setFill()
        path.fill()
        
        // Draw corner brackets
        let cornerLength: CGFloat = 30
        let cornerWidth: CGFloat = 4
        
        UIColor.white.setStroke()
        let bracketPath = UIBezierPath()
        bracketPath.lineWidth = cornerWidth
        
        // Top-left
        bracketPath.move(to: CGPoint(x: scanningRect.minX, y: scanningRect.minY + cornerLength))
        bracketPath.addLine(to: CGPoint(x: scanningRect.minX, y: scanningRect.minY))
        bracketPath.addLine(to: CGPoint(x: scanningRect.minX + cornerLength, y: scanningRect.minY))
        
        // Top-right
        bracketPath.move(to: CGPoint(x: scanningRect.maxX - cornerLength, y: scanningRect.minY))
        bracketPath.addLine(to: CGPoint(x: scanningRect.maxX, y: scanningRect.minY))
        bracketPath.addLine(to: CGPoint(x: scanningRect.maxX, y: scanningRect.minY + cornerLength))
        
        // Bottom-right
        bracketPath.move(to: CGPoint(x: scanningRect.maxX, y: scanningRect.maxY - cornerLength))
        bracketPath.addLine(to: CGPoint(x: scanningRect.maxX, y: scanningRect.maxY))
        bracketPath.addLine(to: CGPoint(x: scanningRect.maxX - cornerLength, y: scanningRect.maxY))
        
        // Bottom-left
        bracketPath.move(to: CGPoint(x: scanningRect.minX + cornerLength, y: scanningRect.maxY))
        bracketPath.addLine(to: CGPoint(x: scanningRect.minX, y: scanningRect.maxY))
        bracketPath.addLine(to: CGPoint(x: scanningRect.minX, y: scanningRect.maxY - cornerLength))
        
        bracketPath.stroke()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        setNeedsDisplay()
    }
}

struct QRCodeScannerView: UIViewControllerRepresentable {
    let onCodeScanned: (String) -> Void
    
    func makeUIViewController(context: Context) -> QRCodeScannerViewController {
        let vc = QRCodeScannerViewController()
        vc.onCodeScanned = onCodeScanned
        return vc
    }
    
    func updateUIViewController(_ uiViewController: QRCodeScannerViewController, context: Context) {}
}

#Preview {
    JoinListView()
}

