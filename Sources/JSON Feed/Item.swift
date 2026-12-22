public import IETF_RFC_3986
public import IETF_RFC_5322
public import IETF_RFC_5646

extension JSONFeed {

    @frozen public struct Item: Hashable {

        public let id: String

        public let url: IETF.RFC.`3986`.URI?

        public let externalURL: IETF.RFC.`3986`.URI?

        public let title: String?

        public let contentHTML: String?

        public let contentText: String?

        public let summary: String?

        public let image: IETF.RFC.`3986`.URI?

        public let bannerImage: IETF.RFC.`3986`.URI?

        public let datePublished: IETF.RFC.`5322`.DateTime?

        public let dateModified: IETF.RFC.`5322`.DateTime?

        public let authors: [Author]?

        public let tags: [String]?

        public let language: IETF.RFC.`5646`.Tag?

        public let attachments: [Attachment]?

        @_disfavoredOverload
        public init(
            id: String,
            url: IETF.RFC.`3986`.URI? = nil,
            externalURL: IETF.RFC.`3986`.URI? = nil,
            title: String? = nil,
            contentHTML: String? = nil,
            contentText: String? = nil,
            summary: String? = nil,
            image: IETF.RFC.`3986`.URI? = nil,
            bannerImage: IETF.RFC.`3986`.URI? = nil,
            datePublished: IETF.RFC.`5322`.DateTime? = nil,
            dateModified: IETF.RFC.`5322`.DateTime? = nil,
            authors: [Author]? = nil,
            tags: [String]? = nil,
            language: IETF.RFC.`5646`.Tag? = nil,
            attachments: [Attachment]? = nil
        ) throws(JSONFeed.Error) {

            guard contentHTML != nil || contentText != nil else {
                throw .itemRequiresContent(
                    description: "Item must have either contentHTML or contentText"
                )
            }

            self.id = id
            self.url = url
            self.externalURL = externalURL
            self.title = title
            self.contentHTML = contentHTML
            self.contentText = contentText
            self.summary = summary
            self.image = image
            self.bannerImage = bannerImage
            self.datePublished = datePublished
            self.dateModified = dateModified
            self.authors = authors
            self.tags = tags
            self.language = language
            self.attachments = attachments
        }
    }
}
