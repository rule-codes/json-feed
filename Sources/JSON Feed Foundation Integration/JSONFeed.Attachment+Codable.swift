#if Foundation

    public import JSON_Feed
    import Cardinal
    import IETF_RFC_3986_Foundation_Integration
    import IETF_RFC_9110
    import IETF_RFC_3986

    extension JSONFeed.Attachment: Encodable, Decodable {

        enum CodingKeys: String, CodingKey {
            case url
            case mimeType = "mime_type"
            case title
            case sizeInBytes = "size_in_bytes"
            case durationInSeconds = "duration_in_seconds"
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            self.init(
                url: try container.decode(IETF.RFC.`3986`.URI.self, forKey: .url),
                mimeType: try container.decode(IETF.RFC.`9110`.MediaType.self, forKey: .mimeType),
                title: try container.decodeIfPresent(String.self, forKey: .title),
                sizeInBytes: try container.decodeIfPresent(UInt.self, forKey: .sizeInBytes).map(Cardinal.init),
                durationInSeconds: try container.decodeIfPresent(
                    UInt.self,
                    forKey: .durationInSeconds
                ).map(Cardinal.init)
            )
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)

            try container.encode(url, forKey: .url)
            try container.encode(mimeType, forKey: .mimeType)
            try container.encodeIfPresent(title, forKey: .title)
            try container.encodeIfPresent(sizeInBytes.map { UInt($0) }, forKey: .sizeInBytes)
            try container.encodeIfPresent(durationInSeconds.map { UInt($0) }, forKey: .durationInSeconds)
        }
    }

#endif
