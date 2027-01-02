import SwiftUI

struct SpeakerInputView: View {
    @ObservedObject var viewModel: TranslationViewModel

    var body: some View {
        VStack(spacing: 16) {

            // Display which speaker is active
            if let speaker = viewModel.activeSpeaker {
                Text("🎙️ Listening to \(speaker.displayName)... tap again to translate")
                    .font(.headline)
                    .foregroundColor(.blue)
            } else {
                Text("Tap who is speaking")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            // One button per speaker: tap to start, tap again to stop
            HStack {
                ForEach(viewModel.sessionSpeakers) { speaker in
                    let isActive = viewModel.activeSpeaker == speaker
                    Button(action: {
                        if isActive {
                            viewModel.stopMicAndCommit()
                        } else {
                            viewModel.startMic(for: speaker)
                        }
                    }) {
                        Label(
                            "\(speaker.displayName) (\(speaker.primaryLanguage.displayName))",
                            systemImage: isActive ? "stop.fill" : "mic.fill"
                        )
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(isActive ? Color.red : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(viewModel.isTranslating || (viewModel.isRecording && !isActive))
                }
            }
        }
        .padding()
    }
}

#Preview {
    SpeakerInputView(viewModel: TranslationViewModel())
}
