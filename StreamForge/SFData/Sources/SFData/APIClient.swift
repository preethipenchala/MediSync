import Foundation
import SFDomain

public enum APIError: Error {
    case invalidURL
    case invalidResponse
}

public final class APIClient {
    public init() {}

    public func fetchJSON<T: Decodable>(from url: URL) async throws -> T {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else { throw APIError.invalidResponse }
        return try JSONDecoder().decode(T.self, from: data)
    }

    public func fetchSampleMediaList() async throws -> [MediaItem] {
        // Generate sample items for the scaffold
        return (1...5).map { i in
            MediaItem(title: "Sample Video \(i)", synopsis: "Sample synopsis \(i)", duration: 60.0 * Double(i), posterURL: nil)
        }
    }
}
