import SwiftUI

struct LiveTranslationView: View {
    @ObservedObject var viewModel: TranslationViewModel

    var body: some View {
        VStack(spacing: 20) {
            Text("Live Translation")
                .font(.headline)

            Picker("Translate between English and", selection: $viewModel.partnerLanguage) {
                ForEach(Language.allCases.filter { $0 != .english }) { language in
                    Text(language.displayName).tag(language)
                }
            }
            .pickerStyle(.segmented)
            .disabled(viewModel.isRecording || viewModel.isTranslating)

            List(viewModel.messages.reversed()) { message in
                MessageBubble(message: message)
            }
            .listStyle(.plain)

            if viewModel.isTranslating {
                ProgressView("Translating...")
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            SpeakerInputView(viewModel: viewModel)
        }
        .padding()
        .onDisappear {
            viewModel.cancelMic()
        }
    }
}

#Preview {
    LiveTranslationView(viewModel: TranslationViewModel())
}
