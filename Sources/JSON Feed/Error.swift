extension JSONFeed {

    @frozen public enum Error: Swift::Error, Hashable {
        case itemRequiresContent(description: String)
        case invalidVersion(description: String)
        case invalidDuration(description: String)
    }
}
