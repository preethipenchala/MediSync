import Foundation

public struct MediaItem: Identifiable, Codable, Sendable {
    public let id: UUID
    public var title: String
    public var synopsis: String?
    public var type: String
    public var genres: [String]
    public var releaseDate: Date
    public var rating: Double
    public var duration: TimeInterval?
    public var posterURL: URL?
    public var backdropURL: URL?
    public var trailerURL: URL?
    public var isInWatchlist: Bool
    public var watchProgress: Double?

    public init(id: UUID = UUID(), title: String, synopsis: String? = nil, type: String = "movie", genres: [String] = [], releaseDate: Date = Date(), rating: Double = 0.0, duration: TimeInterval? = nil, posterURL: URL? = nil, backdropURL: URL? = nil, trailerURL: URL? = nil, isInWatchlist: Bool = false, watchProgress: Double? = nil) {
        self.id = id
        self.title = title
        self.synopsis = synopsis
        self.type = type
        self.genres = genres
        self.releaseDate = releaseDate
        self.rating = rating
        self.duration = duration
        self.posterURL = posterURL
        self.backdropURL = backdropURL
        self.trailerURL = trailerURL
        self.isInWatchlist = isInWatchlist
        self.watchProgress = watchProgress
    }
}
