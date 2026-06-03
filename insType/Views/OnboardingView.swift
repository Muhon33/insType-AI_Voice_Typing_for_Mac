import SwiftUI

struct OnboardingView: View {
    @StateObject private var perms = PermissionManager()
    var onCompletion: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            // LEFT SIDE: Controls
            VStack(alignment: .leading, spacing: 20) {
                Text("Enable core features")
                    .font(.system(size: 32, weight: .bold))
                    .padding(.top, 10)
                
                VStack(spacing: 12) {
                    // Microphone Permission Row
                    PermissionCard(
                        title: perms.isMicrophoneAuthorized ? "Microphone permission granted." : "Allow VoiceOS to use your microphone.",
                        description: "Let VoiceOS transcribe your speech. Only active during dictation.",
                        isGranted: perms.isMicrophoneAuthorized,
                        action: { perms.requestMicrophone() }
                    )
                    
                    // Accessibility Permission Row
                    PermissionCard(
                        title: perms.isAccessibilityAuthorized ? "Accessibility permission granted." : "Allow VoiceOS to insert spoken words.",
                        description: "Let VoiceOS type your spoken words in the textbox.",
                        isGranted: perms.isAccessibilityAuthorized,
                        action: { perms.openAccessibilitySettings() }
                    )
                }
                
                Spacer()
                
                // Continue Button
                if perms.isMicrophoneAuthorized && perms.isAccessibilityAuthorized {
                    Button(action: onCompletion) {
                        Text("Continue to insType Dashboard")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(30)
            .frame(maxWidth: 420)
            
            // RIGHT SIDE: Tutorial Image/GIF Space
            ZStack {
                Color(NSColor.windowBackgroundColor).opacity(0.5)
                
                VStack {
                    // PLACEHOLDER FOR YOUR GIF/IMAGE
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.1))
                        .overlay(
                            VStack {
                                Image(systemName: "cursorarrow.click.2")
                                    .font(.system(size: 36))
                                    .foregroundStyle(.secondary)
                                Text("Add your GIF/Image here\nshowing the Settings toggle")
                                    .multilineTextAlignment(.center)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        )
                        .padding(20)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(width: 770, height: 490)
        .background(VisualEffectView(material: .sidebar, blendingMode: .behindWindow))
    }
}

// Reusable Permission Card component
struct PermissionCard: View {
    let title: String
    let description: String
    let isGranted: Bool
    let action: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Text(description)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                
                if !isGranted {
                    Button(action: action) {
                        Text("Allow")
                            .font(.system(size: 12, weight: .medium))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 6)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(8)
                            .shadow(radius: 1)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 6)
                }
            }
            
            Spacer()
            
            if isGranted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(.blue)
            }
        }
        .padding(16)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isGranted ? Color.blue.opacity(0.3) : Color.clear, lineWidth: 1.5)
        )
    }
}
