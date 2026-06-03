import SwiftUI
import Combine

struct HUDView: View {
    @ObservedObject var state: AppState
    
    var body: some View {
        HStack(spacing: 0) {
            // Left Side: Slanted Waveform Icon (50% smaller)
            WaveformIcon()
                .padding(.leading, 4)
                .padding(.trailing, 8)
            
            // Vertical Divider
            Rectangle()
                .fill(Color.white.opacity(0.15))
                .frame(width: 1, height: 14)
                .padding(.trailing, 8)
            
            // Right Side: Waveform Bars (50% smaller)
            WaveformBars(state: state)
                .padding(.trailing, 10)
        }
        .padding(.all, 4)
        .background(
            VisualEffectView(material: .hudWindow, blendingMode: .withinWindow)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                )
        )
        // Drop shadow following the capsule shape directly, preventing rectangular window shadow borders
        .shadow(color: Color.black.opacity(0.40), radius: 8, x: 0, y: 3)
    }
}

// MARK: - Circular Waveform Icon (50% smaller)
struct WaveformIcon: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 22, height: 22)
                .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
            
            // 4 slanted waveform bars
            HStack(spacing: 1.5) {
                RoundedRectangle(cornerRadius: 0.75)
                    .fill(Color.black)
                    .frame(width: 1.5, height: 7)
                RoundedRectangle(cornerRadius: 0.75)
                    .fill(Color.black)
                    .frame(width: 1.5, height: 11)
                RoundedRectangle(cornerRadius: 0.75)
                    .fill(Color.black)
                    .frame(width: 1.5, height: 9)
                RoundedRectangle(cornerRadius: 0.75)
                    .fill(Color.black)
                    .frame(width: 1.5, height: 5)
            }
            .rotationEffect(.degrees(-20)) // slants the bars
        }
    }
}

// MARK: - Animated Waveform Bars (50% smaller)
struct WaveformBars: View {
    @ObservedObject var state: AppState
    @State private var heights: [CGFloat] = Array(repeating: 2, count: 21) // 21 bars for small scale
    let timer = Timer.publish(every: 0.08, on: .main, in: .common).autoconnect()
    
    var body: some View {
        HStack(spacing: 1.5) {
            ForEach(0..<heights.count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 0.75)
                    .fill(Color.white)
                    .frame(width: 1.5, height: state.dictationState == .recording ? heights[index] : 2)
                    .animation(.spring(response: 0.15, dampingFraction: 0.5), value: heights[index])
            }
        }
        .frame(height: 16)
        .onReceive(timer) { _ in
            guard state.dictationState == .recording else { return }
            // Generate heights with a Gaussian-like bell-curve centered at index 10
            for i in 0..<heights.count {
                let distFromCenter = abs(CGFloat(i - 10))
                let maxPossibleHeight = max(2, 16 - (distFromCenter * 1.3))
                heights[i] = CGFloat.random(in: 2...maxPossibleHeight)
            }
        }
    }
}

// MARK: - Background blur helper
struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}
