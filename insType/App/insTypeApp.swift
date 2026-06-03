import SwiftUI
import KeyboardShortcuts

@main
struct insTypeApp: App {
    // Standard AppState
    @StateObject private var appState = AppState()
    
    // Using AppStorage to persist onboarding status
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    
    var body: some Scene {
        // 1. The Main Dashboard Window
        Window("insType Dashboard", id: "main_dashboard") {
            Group {
                if !hasCompletedOnboarding {
                    OnboardingView(onCompletion: {
                        // Correct way to update AppStorage from a closure
                        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                        self.hasCompletedOnboarding = true
                    })
                } else {
                    DashboardView(state: appState)
                }
            }
            .frame(minWidth: 770, minHeight: 490)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 770, height: 490)

        // 2. The Menu Bar Extra
        MenuBarExtra {
            MenuBarView(state: appState)
        } label: {
            Image(systemName: appState.dictationState == .recording ? "record.circle.fill" : "waveform")
        }
        .menuBarExtraStyle(.window)
        
        // 3. The Settings Scene
        Settings {
            SettingsView(state: appState)
        }
    }
}
