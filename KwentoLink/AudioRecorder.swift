import Foundation
import AVFoundation

/// Records speech to a temporary m4a file.
@MainActor
final class AudioRecorder {
    struct RecorderError: LocalizedError {
        let errorDescription: String?
    }

    private var recorder: AVAudioRecorder?

    func start() async throws {
        guard await AVAudioApplication.requestRecordPermission() else {
            throw RecorderError(errorDescription: "Microphone access is off. Turn it on in Settings.")
        }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .default)
        try session.setActive(true)

        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 24000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        let recorder = try AVAudioRecorder(url: fileURL, settings: settings)
        guard recorder.record() else {
            throw RecorderError(errorDescription: "Recording could not start.")
        }
        self.recorder = recorder
    }

    /// Stops recording and returns the file. The caller deletes it when done.
    func stop() -> URL? {
        guard let recorder else { return nil }
        recorder.stop()
        self.recorder = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        return recorder.url
    }
}
