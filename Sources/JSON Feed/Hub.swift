public import IETF_RFC_3986

extension JSONFeed {

    @frozen public struct Hub: Hashable {

        public let type: String

        public let url: IETF.RFC.`3986`.URI

        public init(
            type: String,
            url: IETF.RFC.`3986`.URI
        ) {
            self.type = type
            self.url = url
        }
    }
}
