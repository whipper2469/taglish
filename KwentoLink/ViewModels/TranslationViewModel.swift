import Foundation
import SwiftUI

@MainActor
final class TranslationViewModel: ObservableObject {

    // MARK: - Published UI state
    @Published var messages: [Message] = []
    @Published var sessionSpeakers: [Speaker] = [
        Speaker(displayName: "You", primaryLanguage: .english),
        Speaker(displayName: "Ana", primaryLanguage: .tagalog)
    ]
    @Published var currentConversation: Conversation? = nil

    @Published var isRecording: Bool = false
    @Published var isTranslating: Bool = false
    @Published var errorMessage: String? = nil
    @Published var activeSpeaker: Speaker? = nil

    // True while the microphone is being set up, so a second tap can't start it twice.
    private var isStarting = false

    // MARK: - Services
    private let recorder = AudioRecorder()
    private let translationService = TranslationService()

    // MARK: - Start a session (called from SessionSetupView)
    func startSession(speakers: [Speaker]) {
        self.sessionSpeakers = speakers
        self.currentConversation = Conversation(
            title: "Session",
            speakers: speakers
        )
    }

    // MARK: - Language of the speaker who isn't using English
    var partnerLanguage: Language {
        get {
            sessionSpeakers.first { $0.primaryLanguage != .english }?.primaryLanguage ?? .tagalog
        }
        set {
            guard let index = sessionSpeakers.firstIndex(where: { $0.primaryLanguage != .english }) else { return }
            let speaker = sessionSpeakers[index]
            sessionSpeakers[index] = Speaker(
                id: speaker.id,
                displayName: speaker.displayName,
                primaryLanguage: newValue
            )
        }
    }

    // MARK: - Start microphone for a specific speaker
    func startMic(for speaker: Speaker) {
        guard !isRecording, !isStarting, !isTranslating else { return }
        isStarting = true
        errorMessage = nil

        Task {
            defer { isStarting = false }
            do {
                try await recorder.start()
                activeSpeaker = speaker
                isRecording = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Stop mic and translate what was said
    func stopMicAndCommit() {
        guard isRecording else { return }
        isRecording = false
        guard let speaker = activeSpeaker, let file = recorder.stop() else { return }
        activeSpeaker = nil

        let source = speaker.primaryLanguage
        let target: Language = (source == .english) ? partnerLanguage : .english
        isTranslating = true

        Task {
            defer {
                isTranslating = false
                try? FileManager.default.removeItem(at: file)
            }
            do {
                let result = try await translationService.translate(audioFile: file, from: source, to: target)
                messages.append(Message(
                    speaker: speaker,
                    originalText: result.original,
                    translatedText: result.translated
                ))
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Stop mic and throw the recording away
    func cancelMic() {
        guard isRecording else { return }
        isRecording = false
        activeSpeaker = nil
        if let file = recorder.stop() {
            try? FileManager.default.removeItem(at: file)
        }
    }
}
