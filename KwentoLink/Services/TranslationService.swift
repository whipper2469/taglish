import Foundation

struct Translation: Decodable {
    let original: String
    let translated: String
}

/// Sends a recording to our own server, which uses OpenAI to transcribe and translate it.
/// The address and token come from ServerConfig.plist (see README.md).
struct TranslationService {
    private struct ServerConfig: Decodable {
        let ServerURL: String
        let AppToken: String
    }

    private struct ServerError: Decodable {
        let error: String
    }

    struct ServiceError: LocalizedError {
        let errorDescription: String?
    }

    func translate(audioFile: URL, from source: Language, to target: Language) async throws -> Translation {
        let config = try loadConfig()

        guard let base = URL(string: config.ServerURL),
              var components = URLComponents(
                url: base.appendingPathComponent("translate"),
                resolvingAgainstBaseURL: false
              ) else {
            throw ServiceError(errorDescription: "ServerURL in ServerConfig.plist is not a valid address.")
        }
        components.queryItems = [
            URLQueryItem(name: "from", value: source.rawValue),
            URLQueryItem(name: "to", value: target.rawValue)
        ]
        guard let url = components.url else {
            throw ServiceError(errorDescription: "ServerURL in ServerConfig.plist is not a valid address.")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("Bearer \(config.AppToken)", forHTTPHeaderField: "Authorization")
        request.setValue("audio/mp4", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await URLSession.shared.upload(for: request, fromFile: audioFile)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            let message = (try? JSONDecoder().decode(ServerError.self, from: data))?.error
            throw ServiceError(errorDescription: message ?? "The translation server could not be reached.")
        }
        return try JSONDecoder().decode(Translation.self, from: data)
    }

    private func loadConfig() throws -> ServerConfig {
        guard let url = Bundle.main.url(forResource: "ServerConfig", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let config = try? PropertyListDecoder().decode(ServerConfig.self, from: data) else {
            throw ServiceError(errorDescription: "ServerConfig.plist is missing or incomplete. See README.md.")
        }
        return config
    }
}
