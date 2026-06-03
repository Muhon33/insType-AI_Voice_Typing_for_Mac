import Foundation
import KeyboardShortcuts
import AppKit // <--- ADD THIS

extension KeyboardShortcuts.Name {
    static let toggleDictation = Self("toggleDictation", default: .init(.space, modifiers: [.option]))
}

enum DictationState: Equatable {
    case idle, recording, processing, error(String)
    var description: String {
        switch self {
        case .idle: return "Ready"
        case .recording: return "Listening..."
        case .processing: return "Transcribing..."
        case .error(let msg): return msg
        }
    }
}
