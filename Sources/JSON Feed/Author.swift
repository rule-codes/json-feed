public import IETF_RFC_3986

extension JSONFeed {

    @frozen public struct Author: Hashable {

        public let name: String?

        public let url: IETF.RFC.`3986`.URI?

        public let avatar: IETF.RFC.`3986`.URI?

        public init(
            name: String? = nil,
            url: IETF.RFC.`3986`.URI? = nil,
            avatar: IETF.RFC.`3986`.URI? = nil
        ) {
            self.name = name
            self.url = url
            self.avatar = avatar
        }
    }
}

extension JSONFeed.Author: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self.init(name: value, url: nil, avatar: nil)
    }
}
