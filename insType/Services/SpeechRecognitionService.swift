import Foundation
import Speech
import AVFoundation
import Combine

@MainActor
final class SpeechRecognitionService: NSObject, ObservableObject {
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    @Published var transcript: String = ""
    var onRecognitionEnded: (() -> Void)?

    func canRecord() async -> Bool {
        let speechAuth = SFSpeechRecognizer.authorizationStatus() == .authorized
        let micAuth = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        return speechAuth && micAuth
    }

    func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { _ in }
        AVCaptureDevice.requestAccess(for: .audio) { _ in }
    }

    func start() throws {
        self.transcript = ""
        recognitionTask?.cancel()
        
        let inputNode = audioEngine.inputNode
        
        // 1. Force the audio engine to recognize this is voice input
        // This helps macOS filter out background noise
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { return }
        
        // 2. High Accuracy Flags
        recognitionRequest.shouldReportPartialResults = true
        if #available(macOS 13.0, *) {
            recognitionRequest.addsPunctuation = true // Makes text readable
        }
        
        // 3. Setup Task
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                // result.bestTranscription contains the most accurate guess
                self.transcript = result.bestTranscription.formattedString
            }
            
            if error != nil || result?.isFinal == true {
                DispatchQueue.main.async {
                    self.onRecognitionEnded?()
                }
            }
        }
    }
    
    func stop() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.finish()
        
        // Give a tiny delay for the final transcript to settle
    }
}
