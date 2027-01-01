import Foundation
import SwiftUI

@MainActor
final class TranslationViewModel: ObservableObject {

    // MARK: - Published UI state
    @Published var messages: [Message] = []
    @Published var sessionSpeakers: [Speaker] = []
    @Published var currentConversation: Conversation? = nil

    @Published var isRecording: Bool = false
    @Published var livePartial: String = ""
    @Published var errorMessage: String? = nil
    @Published var activeSpeaker: Speaker? = nil

    @Published private(set) var sourceLanguage: Language = .english
    @Published private(set) var targetLanguage: Language = .tagalog

    // MARK: - Services
    private let speechService = SpeechService()
    private let openAIService = OpenAIService()

    // MARK: - Start a session (called from SessionSetupView)
    func startSession(speakers: [Speaker]) {
        self.sessionSpeakers = speakers
        self.currentConversation = Conversation(
            title: "Session",
            speakers: speakers
        )
        print("✅ Started session with \(speakers.count) speakers.")
    }

    // MARK: - Language selection
    // Picking the language already used on the other side swaps the two.
    func selectSource(_ language: Language) {
        if language == targetLanguage { targetLanguage = sourceLanguage }
        sourceLanguage = language
    }

    func selectTarget(_ language: Language) {
        if language == sourceLanguage { sourceLanguage = targetLanguage }
        targetLanguage = language
    }

    // MARK: - Start microphone for a specific speaker
    func startMic(for speaker: Speaker) {
        guard !isRecording else { return }
        isRecording = true
        activeSpeaker = speaker
        livePartial = ""
        errorMessage = nil

        Task {
            do {
                try await speechService.startStreaming(
                    locale: speaker.primaryLanguage.speechLocale,
                    onPartial: { [weak self] partial in
                        Task { @MainActor in
                            guard let self, self.isRecording else { return }
                            self.livePartial = partial
                        }
                    }
                )
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isRecording = false
                }
            }
        }
    }

    // MARK: - Stop mic and commit current partial as a translated message
    func stopMicAndCommit() {
        guard isRecording else { return }
        speechService.stop()
        isRecording = false

        guard let speaker = activeSpeaker else { return }
        let original = livePartial
        livePartial = ""
        translate(original, from: speaker)
    }

    // MARK: - Translate text and append it as a message
    func translate(_ text: String, from speaker: Speaker) {
        let original = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !original.isEmpty else { return }
        errorMessage = nil

        // A speaker of the target language is translated back into the source language
        let target = (speaker.primaryLanguage == targetLanguage) ? sourceLanguage : targetLanguage

        Task {
            do {
                let translated = try await openAIService.translateText(
                    text: original,
                    from: speaker.primaryLanguage,
                    to: target
                )

                let msg = Message(
                    speaker: speaker,
                    originalText: original,
                    translatedText: translated
                )

                await MainActor.run {
                    self.messages.append(msg)
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
