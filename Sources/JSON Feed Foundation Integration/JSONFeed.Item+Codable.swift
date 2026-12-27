#if Foundation

    public import JSON_Feed
    import IETF_RFC_3339
    import IETF_RFC_3986_Foundation_Integration
    import IETF_RFC_5322
    import IETF_RFC_5322_Foundation_Integration
    import IETF_RFC_5646
    import IETF_RFC_3986
    import Time

    extension JSONFeed.Item: Encodable, Decodable {

        enum CodingKeys: String, CodingKey {
            case id
            case url
            case externalURL = "external_url"
            case title
            case contentHTML = "content_html"
            case contentText = "content_text"
            case summary
            case image
            case bannerImage = "banner_image"
            case datePublished = "date_published"
            case dateModified = "date_modified"
            case authors
            case tags
            case language
            case attachments
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)

            try self.init(
                id: try container.decode(String.self, forKey: .id),
                url: try container.decodeIfPresent(IETF.RFC.`3986`.URI.self, forKey: .url),
                externalURL: try container.decodeIfPresent(IETF.RFC.`3986`.URI.self, forKey: .externalURL),
                title: try container.decodeIfPresent(String.self, forKey: .title),
                contentHTML: try container.decodeIfPresent(String.self, forKey: .contentHTML),
                contentText: try container.decodeIfPresent(String.self, forKey: .contentText),
                summary: try container.decodeIfPresent(String.self, forKey: .summary),
                image: try container.decodeIfPresent(IETF.RFC.`3986`.URI.self, forKey: .image),
                bannerImage: try container.decodeIfPresent(IETF.RFC.`3986`.URI.self, forKey: .bannerImage),
                datePublished: try Self.date(
                    container.decodeIfPresent(String.self, forKey: .datePublished),
                    in: container,
                    forKey: .datePublished
                ),
                dateModified: try Self.date(
                    container.decodeIfPresent(String.self, forKey: .dateModified),
                    in: container,
                    forKey: .dateModified
                ),
                authors: try container.decodeIfPresent([JSONFeed.Author].self, forKey: .authors),
                tags: try container.decodeIfPresent([String].self, forKey: .tags),
                language: Self.language(in: container),
                attachments: try container.decodeIfPresent(
                    [JSONFeed.Attachment].self,
                    forKey: .attachments
                )
            )
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)

            try container.encode(id, forKey: .id)
            try container.encodeIfPresent(url, forKey: .url)
            try container.encodeIfPresent(externalURL, forKey: .externalURL)
            try container.encodeIfPresent(title, forKey: .title)
            try container.encodeIfPresent(contentHTML, forKey: .contentHTML)
            try container.encodeIfPresent(contentText, forKey: .contentText)
            try container.encodeIfPresent(summary, forKey: .summary)
            try container.encodeIfPresent(image, forKey: .image)
            try container.encodeIfPresent(bannerImage, forKey: .bannerImage)
            try container.encodeIfPresent(Self.string(datePublished, at: encoder, forKey: .datePublished), forKey: .datePublished)
            try container.encodeIfPresent(Self.string(dateModified, at: encoder, forKey: .dateModified), forKey: .dateModified)
            try container.encodeIfPresent(authors, forKey: .authors)
            try container.encodeIfPresent(tags, forKey: .tags)
            try container.encodeIfPresent(language, forKey: .language)
            try container.encodeIfPresent(attachments, forKey: .attachments)
        }
    }

    extension JSONFeed.Item {

        fileprivate static func string(
            _ date: IETF.RFC.`5322`.DateTime?,
            at encoder: some Encoder,
            forKey key: CodingKeys
        ) throws(EncodingError) -> String? {
            guard let date else {
                return nil
            }
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try date.rfc3339().description
            } catch {
                throw EncodingError.invalidValue(
                    date,
                    EncodingError.Context(
                        codingPath: encoder.codingPath + [key],
                        debugDescription: "RFC 3339 cannot write this date: \(error)"
                    )
                )
            }
        }

        fileprivate static func date(
            _ string: String?,
            in container: KeyedDecodingContainer<CodingKeys>,
            forKey key: CodingKeys
        ) throws(DecodingError) -> IETF.RFC.`5322`.DateTime? {
            guard let string else {
                return nil
            }
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return IETF.RFC.`5322`.DateTime(rfc3339: try IETF.RFC.`3339`.DateTime(string))
            } catch {
                throw DecodingError.dataCorruptedError(
                    forKey: key,
                    in: container,
                    debugDescription: "Expected an RFC 3339 date, got: \(string)"
                )
            }
        }
    }

    extension IETF.RFC.`5322`.DateTime {

        fileprivate init(rfc3339 dateTime: IETF.RFC.`3339`.DateTime) {
            let offset = Int64(dateTime.offset.seconds)
            self.init(
                secondsSinceEpoch: Int64(dateTime.time.seconds) - offset,
                timezoneOffsetSeconds: offset
            )
        }

        fileprivate func rfc3339() throws(IETF.RFC.`3339`.DateTime.Error) -> IETF.RFC.`3339`.DateTime {
            let offset: IETF.RFC.`3339`.Offset
            do throws(IETF.RFC.`3339`.Offset.Error) {
                offset = timezoneOffsetSeconds == 0 ? .utc : try IETF.RFC.`3339`.Offset(seconds: timezoneOffsetSeconds)
            } catch {
                offset = .utc
            }
            return try IETF.RFC.`3339`.DateTime(
                Time.Instant(secondsSinceUnixEpoch: secondsSinceEpoch),
                offset: offset
            )
        }
    }

    extension JSONFeed.Item {

        fileprivate static func language(
            in container: KeyedDecodingContainer<CodingKeys>
        ) -> IETF.RFC.`5646`.Tag? {
            do {
                return try container.decodeIfPresent(IETF.RFC.`5646`.Tag.self, forKey: .language)
            } catch {
                return nil
            }
        }
    }

#endif
