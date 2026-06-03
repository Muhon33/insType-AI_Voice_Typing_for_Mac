import SwiftUI
import KeyboardShortcuts

struct SettingsView: View {
    @ObservedObject var state: AppState
    
    var body: some View {
        TabView {
            GeneralSettingsView(state: state)
                .tabItem {
                    Label("General", systemImage: "gearshape")
                }
            
            DictationSettingsView(state: state)
                .tabItem {
                    Label("Dictation", systemImage: "waveform.and.mic")
                }
            
            HotkeySettingsView()
                .tabItem {
                    Label("Shortcut", systemImage: "keyboard")
                }
            
            AboutView()
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .frame(width: 500, height: 350) // Standard Mac utility size
    }
}

// MARK: - Subviews

struct GeneralSettingsView: View {
    @ObservedObject var state: AppState
    
    var body: some View {
        Form {
            Section {
                Toggle("Show Dock Icon", isOn: $state.showDockIcon)
                    .toggleStyle(.switch)
                Text("When enabled, insType will appear in your Command-Tab switcher and Dock.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Section {
                Toggle("Launch at Login", isOn: .constant(true))
                    .toggleStyle(.switch)
            }
        }
        .formStyle(.grouped)
    }
}

struct DictationSettingsView: View {
    @ObservedObject var state: AppState
    
    var body: some View {
        Form {
            Section(header: Text("Accuracy & Processing")) {
                Toggle("Auto-Punctuation", isOn: .constant(true))
                    .toggleStyle(.switch)
                
                Toggle("On-Device Recognition Only", isOn: .constant(false))
                    .toggleStyle(.switch)
                
                Text("Disabling 'On-Device' may improve accuracy by using Apple's online servers, but requires an internet connection.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Section(header: Text("Language")) {
                Picker("Primary Language", selection: .constant("en-US")) {
                    Text("English (United States)").tag("en-US")
                    Text("English (United Kingdom)").tag("en-GB")
                }
            }
        }
        .formStyle(.grouped)
    }
}

struct HotkeySettingsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "globe")
                .font(.system(size: 44))
                .foregroundStyle(.blue)
            
            Text("Function (Fn / Globe) Key Shortcuts")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "1.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Hold to Record")
                            .font(.headline.bold())
                        Text("Hold the Fn key to dictate, then release it to insert your text automatically.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "2.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Double-Tap for Continuous Mode")
                            .font(.headline.bold())
                        Text("Double-press the Fn key to start recording. Tap Fn again to stop and insert.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding()
    }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: 12) {
            // Put your logo image here
            Image(systemName: "waveform.circle.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 80, height: 80)
                .foregroundStyle(.blue)
            
            Text("insType")
                .font(.system(size: 24, weight: .bold))
            
            Text("Version 1.0.0")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Divider().frame(width: 200)
            
            Text("Native Speech-to-Text Utility")
                .font(.caption)
            
            Link("Visit Website", destination: URL(string: "https://example.com")!)
                .font(.caption)
                .padding(.top, 10)
        }
    }
}
