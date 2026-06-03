import AppKit

class HotkeyManager {
    private var lastTapTime: Date = Date.distantPast
    private var isHolding = false
    
    var onHoldStarted: () -> Void = {}
    var onHoldEnded: () -> Void = {}
    var onDoubleTap: () -> Void = {}

    init() {
        // Monitor global key changes (when app is in background)
        NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleEvent(event)
        }
        
        // Monitor local key changes (when app is in foreground)
        NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleEvent(event)
            return event
        }
    }

    private func handleEvent(_ event: NSEvent) {
        // 0x3f (63) is the virtual key code for the Fn/Globe key on macOS keyboards
        guard event.keyCode == 0x3f else { return }
        
        let isFnPressed = event.modifierFlags.contains(.function)
        
        if isFnPressed && !isHolding {
            isHolding = true
            let now = Date()
            if now.timeIntervalSince(lastTapTime) < 0.3 {
                onDoubleTap()
            } else {
                onHoldStarted()
            }
            lastTapTime = now
        } else if !isFnPressed && isHolding {
            isHolding = false
            onHoldEnded()
        }
    }
}
