import SwiftUI

struct LiveTranslationView: View {
    @ObservedObject var viewModel: TranslationViewModel
    @State private var typedText = ""

    private var speaker: Speaker {
        Speaker(displayName: "You", primaryLanguage: viewModel.sourceLanguage)
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Live Translation")
                .font(.headline)

            HStack {
                languagePicker("From", selection: Binding(
                    get: { viewModel.sourceLanguage },
                    set: { viewModel.selectSource($0) }
                ))
                Image(systemName: "arrow.right")
                languagePicker("To", selection: Binding(
                    get: { viewModel.targetLanguage },
                    set: { viewModel.selectTarget($0) }
                ))
            }
            .disabled(viewModel.isRecording)

            // Show last translated message
            Text(viewModel.messages.last?.translatedText ?? "—")
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(uiColor: .systemGray6))
                .cornerRadius(10)

            if viewModel.isRecording {
                Text(viewModel.livePartial)
                    .foregroundColor(.secondary)
            }

            // Typed input, for languages without speech recognition
            HStack {
                TextField("Type in \(viewModel.sourceLanguage.displayName)...", text: $typedText)
                    .textFieldStyle(.roundedBorder)
                Button("Translate") {
                    viewModel.translate(typedText, from: speaker)
                    typedText = ""
                }
                .disabled(typedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            // Mic button
            Button(action: {
                if viewModel.isRecording {
                    viewModel.stopMicAndCommit()
                } else {
                    viewModel.startMic(for: speaker)
                }
            }) {
                Label(
                    viewModel.isRecording ? "Stop Listening" : "Start Listening",
                    systemImage: viewModel.isRecording ? "stop.fill" : "mic.fill"
                )
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isRecording ? Color.red : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .font(.title3.bold())
            }
            .padding(.top, 30)

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
            }

            Spacer()
        }
        .padding()
        .onDisappear {
           // $viewModel.stopMicAndCommit(){
           //     print ("Testing Code")
          //  }
        }
    }

    private func languagePicker(_ title: String, selection: Binding<Language>) -> some View {
        Picker(title, selection: selection) {
            ForEach(Language.allCases) { language in
                Text(language.displayName).tag(language)
            }
        }
    }
}

#Preview {
    LiveTranslationView(viewModel: TranslationViewModel())
}
