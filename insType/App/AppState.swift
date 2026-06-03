import SwiftUI
import Combine

@MainActor
class AppState: ObservableObject {
    @Published var dictationState: DictationState = .idle
    @Published var showOnboarding = false
    @Published var isContinuousMode = false
    @Published var showDockIcon = false {
        didSet {
            UserDefaults.standard.set(showDockIcon, forKey: "showDockIcon")
            updateDockIconPresence()
        }
    }
    
    private let hotkeyManager = HotkeyManager()
    private let speechService = SpeechRecognitionService()
    private var hudWindow: NSWindow?
    private var justStoppedContinuous = false

    init() {
        self.showOnboarding = !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.showDockIcon = UserDefaults.standard.bool(forKey: "showDockIcon")
        setupHotkeyLogic()
        updateDockIconPresence()
        
        // Handle automatic termination or errors in speech recognition (e.g., silence or system timeout)
        speechService.onRecognitionEnded = { [weak self] in
            self?.stopAndInsert()
        }
    }

    private func setupHotkeyLogic() {
        // 1. Hold Fn to Record
        hotkeyManager.onHoldStarted = { [weak self] in
            guard let self = self else { return }
            if self.isContinuousMode {
                // If in continuous mode, press Fn again to stop recording and exit continuous mode
                self.isContinuousMode = false
                self.stopAndInsert()
                self.justStoppedContinuous = true
            } else {
                self.startRecording()
            }
        }
        
        hotkeyManager.onHoldEnded = { [weak self] in
            guard let self = self else { return }
            if self.justStoppedContinuous {
                self.justStoppedContinuous = false
            } else if !self.isContinuousMode {
                self.stopAndInsert()
            }
        }
        
        // 2. Double Tap Fn to Toggle Continuous
        hotkeyManager.onDoubleTap = { [weak self] in
            guard let self = self else { return }
            self.isContinuousMode = true
            self.startRecording()
        }
    }

    func startRecording() {
        guard dictationState != .recording else { return }
        dictationState = .recording
        showHUD()
        try? speechService.start()
    }

    func stopAndInsert() {
        guard dictationState == .recording else { return }
        dictationState = .idle
        let text = speechService.transcript
        speechService.stop()
        TextInsertionService.shared.insert(text)
        hideHUD()
    }

    // Floating Waveform Management
    private func showHUD() {
        guard hudWindow == nil else { return }
        
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 150, height: 48),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false)
        
        panel.level = .mainMenu // Always on top
        panel.isFloatingPanel = true
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false // Turn off window-level rectangular shadow; SwiftUI handles the capsule shadow
        panel.contentView = NSHostingView(rootView: HUDView(state: self))
        
        // Position above the Dock
        if let screen = NSScreen.main {
            let x = (screen.frame.width - 150) / 2
            panel.setFrameOrigin(NSPoint(x: x, y: 100))
        }
        
        panel.orderFront(nil)
        self.hudWindow = panel
    }

    private func hideHUD() {
        hudWindow?.close()
        hudWindow = nil
    }
    
    private func updateDockIconPresence() {
        if showDockIcon {
            NSApp.setActivationPolicy(.regular)
        } else {
            NSApp.setActivationPolicy(.accessory)
        }
    }
    
    func openMainDashboard() {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        // Code to open DashboardView window
    }
}
