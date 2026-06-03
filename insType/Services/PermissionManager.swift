import Foundation
import AVFoundation
import Speech
import ApplicationServices
import AppKit
import Combine

@MainActor
class PermissionManager: ObservableObject {
    @Published var isMicrophoneAuthorized = false
    @Published var isAccessibilityAuthorized = false
    
    init() {
        checkAllPermissions()
    }
    
    func checkAllPermissions() {
        // Check Microphone
        isMicrophoneAuthorized = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        
        // Check Accessibility
        isAccessibilityAuthorized = AXIsProcessTrusted()
    }
    
    func requestMicrophone() {
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            DispatchQueue.main.async {
                self.isMicrophoneAuthorized = granted
            }
        }
    }
    
    func openAccessibilitySettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
        
        // Start a timer to poll for changes since macOS doesn't notify us
        // when the user toggles the switch in System Settings
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if AXIsProcessTrusted() {
                DispatchQueue.main.async {
                    self.isAccessibilityAuthorized = true
                    timer.invalidate()
                }
            }
        }
    }
}
