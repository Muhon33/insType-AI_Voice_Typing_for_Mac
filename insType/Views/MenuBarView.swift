import SwiftUI
import KeyboardShortcuts

struct MenuBarView: View {
    @ObservedObject var state: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Status Header
            HStack {
                Image(systemName: state.dictationState == .recording ? "waveform.circle.fill" : "waveform")
                    .foregroundStyle(state.dictationState == .recording ? .red : .blue)
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text("insType")
                        .font(.headline)
                    Text(state.dictationState.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Divider()
            
            // Fast Shortcut Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Shortcut")
                    Spacer()
                    Text("Fn Key")
                        .font(.body.bold())
                        .foregroundColor(.blue)
                }
                Text("Hold to record / Double-tap for continuous")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            
            Divider()
            
            // THE SETTINGS BUTTON
            // This is the native macOS 14+ way to open the Settings window
            SettingsLink {
                Label("Settings...", systemImage: "gearshape")
            }
            .buttonStyle(.plain)
            
            Button(role: .destructive) {
                NSApplication.shared.terminate(nil)
            } label: {
                Label("Quit insType", systemImage: "power")
            }
            .buttonStyle(.plain)
            .keyboardShortcut("q")
        }
        .padding()
        .frame(width: 220)
    }
}
