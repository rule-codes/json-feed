public import IETF_RFC_3986
public import IETF_RFC_5646

extension JSONFeed {

    @frozen public struct Feed: Hashable {

        public let version: IETF.RFC.`3986`.URI

        public let title: String

        public let homePageURL: IETF.RFC.`3986`.URI?

        public let feedURL: IETF.RFC.`3986`.URI?

        public let description: String?

        public let userComment: String?

        public let nextURL: IETF.RFC.`3986`.URI?

        public let icon: IETF.RFC.`3986`.URI?

        public let favicon: IETF.RFC.`3986`.URI?

        public let authors: [Author]?

        public let language: IETF.RFC.`5646`.Tag?

        public let expired: Bool?

        public let hubs: [Hub]?

        public let items: [Item]

        @_disfavoredOverload
        public init(
            version: IETF.RFC.`3986`.URI = JSONFeed.Feed.currentVersion,
            title: String,
            homePageURL: IETF.RFC.`3986`.URI? = nil,
            feedURL: IETF.RFC.`3986`.URI? = nil,
            description: String? = nil,
            userComment: String? = nil,
            nextURL: IETF.RFC.`3986`.URI? = nil,
            icon: IETF.RFC.`3986`.URI? = nil,
            favicon: IETF.RFC.`3986`.URI? = nil,
            authors: [Author]? = nil,
            language: IETF.RFC.`5646`.Tag? = nil,
            expired: Bool? = nil,
            hubs: [Hub]? = nil,
            items: [Item] = []
        ) {
            self.version = version
            self.title = title
            self.homePageURL = homePageURL
            self.feedURL = feedURL
            self.description = description
            self.userComment = userComment
            self.nextURL = nextURL
            self.icon = icon
            self.favicon = favicon
            self.authors = authors
            self.language = language
            self.expired = expired
            self.hubs = hubs
            self.items = items
        }
    }
}

extension JSONFeed.Feed {

    public static let currentVersion = IETF.RFC.`3986`.URI(unchecked: "https://jsonfeed.org/version/1.1")

    public static let legacyVersion = IETF.RFC.`3986`.URI(unchecked: "https://jsonfeed.org/version/1")
}
