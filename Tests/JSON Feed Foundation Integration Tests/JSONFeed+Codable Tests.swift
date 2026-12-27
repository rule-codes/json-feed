#if Foundation

    import Cardinal
    import IANA_Media_Types
    import Foundation
    import JSON_Feed
    import JSON_Feed_Foundation_Integration
    import IETF_RFC_5322
    import IETF_RFC_5646
    import IETF_RFC_9110
    import Testing
    import IETF_RFC_3986

    @Suite
    struct `JSONFeed+Codable Tests` {

        @Test
        func `a feed round trips through JSON`() throws {
            let feed = JSONFeed.Feed(
                title: "My Blog",
                homePageURL: try IETF.RFC.`3986`.URI("https://example.com"),
                feedURL: try IETF.RFC.`3986`.URI("https://example.com/feed.json"),
                authors: ["Jane Doe"],
                items: [
                    try JSONFeed.Item(
                        id: "1",
                        url: try IETF.RFC.`3986`.URI("https://example.com/post1"),
                        title: "First Post",
                        contentHTML: "<p>Hello, world!</p>",
                        datePublished: try IETF.RFC.`5322`.DateTime(year: 2025, month: 1, day: 1)
                    )
                ]
            )

            let encoded = try JSONEncoder().encode(feed)

            #expect(try JSONDecoder().decode(JSONFeed.Feed.self, from: encoded) == feed)
        }

        @Test
        func `hubs and attachments survive JSON under their specified member names`() throws {
            let url = try IETF.RFC.`3986`.URI("https://example.com/episode.mp3")
            let attachments = [
                JSONFeed.Attachment(url: url, mimeType: .mp3, title: "A", sizeInBytes: Cardinal(UInt(1)), durationInSeconds: Cardinal(UInt(180))),
                try JSONFeed.Attachment(url: url, mimeType: .mp3, sizeInBytes: Cardinal(UInt(2)), duration: .seconds(90)),
            ]
            let feed = JSONFeed.Feed(
                title: "My Blog",
                hubs: [JSONFeed.Hub(type: "WebSub", url: url)],
                items: [try JSONFeed.Item(id: "1", contentText: "Hello", attachments: attachments)]
            )

            let encoded = try JSONEncoder().encode(feed)
            let written = String(decoding: encoded, as: UTF8.self)
            let read = try JSONDecoder().decode(JSONFeed.Feed.self, from: encoded)

            #expect(read == feed)
            #expect(read.items.first?.attachments?.map(\.duration) == [.seconds(180), .seconds(90)])
            #expect(
                ["\"hubs\"", "\"mime_type\"", "\"size_in_bytes\"", "\"duration_in_seconds\""].allSatisfy { written.contains($0) }
            )
        }

        @Test
        func `a feed decodes the specified member names`() throws {
            let document = """
                {
                  "version": "https://jsonfeed.org/version/1.1",
                  "title": "My Blog",
                  "home_page_url": "https://example.com",
                  "items": [
                    {
                      "id": "1",
                      "content_text": "Hello, world!",
                      "external_url": "https://external.example.com"
                    }
                  ]
                }
                """

            let feed = try JSONDecoder().decode(
                JSONFeed.Feed.self,
                from: Data(document.utf8)
            )

            #expect(feed.homePageURL?.value == "https://example.com")
            #expect(feed.items.first?.externalURL?.value == "https://external.example.com")
            #expect(feed.items.first?.contentText == "Hello, world!")
        }

        @Test
        func `a feed of an unknown version is rejected`() throws {
            let document = """
                {
                  "version": "https://jsonfeed.org/version/2",
                  "title": "My Blog",
                  "items": []
                }
                """

            #expect(
                throws: JSONFeed.Error.invalidVersion(
                    description: "Expected version 1.1 or 1, got: https://jsonfeed.org/version/2"
                )
            ) {
                _ = try JSONDecoder().decode(JSONFeed.Feed.self, from: Data(document.utf8))
            }
        }

        @Test
        func `an item without content is rejected while decoding`() throws {
            let document = """
                {
                  "version": "https://jsonfeed.org/version/1.1",
                  "title": "My Blog",
                  "items": [{ "id": "1" }]
                }
                """

            #expect(throws: JSONFeed.Error.self) {
                _ = try JSONDecoder().decode(JSONFeed.Feed.self, from: Data(document.utf8))
            }
        }

        @Test
        func `an attachment codes its duration in seconds`() throws {
            let attachment = try JSONFeed.Attachment(
                url: try IETF.RFC.`3986`.URI("https://example.com/audio.mp3"),
                mimeType: .mp3,
                duration: .seconds(180)
            )

            let encoded = try JSONEncoder().encode(attachment)
            let decoded = try JSONDecoder().decode(JSONFeed.Attachment.self, from: encoded)

            #expect(decoded == attachment)
            #expect(decoded.durationInSeconds == 180)
        }

        @Test
        func `an item decodes RFC 3339 dates as the specification writes them`() throws {
            let document = """
                {
                  "id": "2347259",
                  "url": "https://example.org/2347259",
                  "content_text": "Cats are neat.",
                  "date_published": "2010-02-07T14:04:00-05:00",
                  "date_modified": "2010-02-07T19:04:00.5Z"
                }
                """

            let item = try JSONDecoder().decode(JSONFeed.Item.self, from: Data(document.utf8))

            #expect(item.datePublished?.secondsSinceEpoch == 1_265_569_440)
            #expect(item.datePublished?.timezoneOffsetSeconds == -18_000)
            #expect(item.dateModified?.secondsSinceEpoch == 1_265_569_440)
        }

        @Test
        func `an item encodes its dates in RFC 3339`() throws {
            let item = try JSONFeed.Item(
                id: "1",
                contentText: "Hello",
                datePublished: try IETF.RFC.`5322`.DateTime(year: 2025, month: 1, day: 1),
                dateModified: try IETF.RFC.`5322`.DateTime(
                    year: 2025,
                    month: 1,
                    day: 2,
                    hour: 9,
                    minute: 30,
                    timezoneOffsetSeconds: 3_600
                )
            )

            let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(item)) as? [String: Any]

            #expect(object?["date_published"] as? String == "2025-01-01T00:00:00Z")
            #expect(object?["date_modified"] as? String == "2025-01-02T09:30:00+01:00")
        }

        @Test(arguments: [(253_402_300_800, 0), (253_402_300_799, 3_600), (-62_167_219_201, 0)])
        func `an item with a date outside the years 0000 to 9999 is refused while encoding`(
            seconds: Int64,
            offsetSeconds: Int64
        ) throws {
            let item = try JSONFeed.Item(
                id: "1",
                contentText: "Hello",
                datePublished: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: seconds, timezoneOffsetSeconds: offsetSeconds)
            )

            #expect(throws: EncodingError.self) {
                _ = try JSONEncoder().encode(item)
            }
        }

        @Test
        func `an item with an RFC 5322 date is rejected while decoding`() throws {
            let document = """
                {
                  "id": "1",
                  "content_text": "Hello",
                  "date_published": "Wed, 01 Jan 2025 00:00:00 +0000"
                }
                """

            #expect(throws: DecodingError.self) {
                _ = try JSONDecoder().decode(JSONFeed.Item.self, from: Data(document.utf8))
            }
        }

        static func encoder() -> JSONEncoder {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
            return encoder
        }

        @Test
        func `a feed with every member is written and read as the specification names them`() throws {
            let document = [
                #"{"authors":[{"avatar":"https://a.example/i.png","name":"A","url":"https://a.example"}],"#,
                #""description":"D","expired":true,"favicon":"https://example.com/f.ico","#,
                #""feed_url":"https://example.com/feed.json","home_page_url":"https://example.com","#,
                #""hubs":[{"type":"WebSub","url":"https://example.com/hub"}],"icon":"https://example.com/i.png","#,
                #""items":[],"language":"en-US","next_url":"https://example.com/2.json","title":"T","#,
                #""user_comment":"C","version":"https://jsonfeed.org/version/1.1"}"#,
            ].joined()
            let feed = JSONFeed.Feed(
                title: "T",
                homePageURL: try IETF.RFC.`3986`.URI("https://example.com"),
                feedURL: try IETF.RFC.`3986`.URI("https://example.com/feed.json"),
                description: "D",
                userComment: "C",
                nextURL: try IETF.RFC.`3986`.URI("https://example.com/2.json"),
                icon: try IETF.RFC.`3986`.URI("https://example.com/i.png"),
                favicon: try IETF.RFC.`3986`.URI("https://example.com/f.ico"),
                authors: [
                    JSONFeed.Author(
                        name: "A",
                        url: try IETF.RFC.`3986`.URI("https://a.example"),
                        avatar: try IETF.RFC.`3986`.URI("https://a.example/i.png")
                    )
                ],
                language: try IETF.RFC.`5646`.Tag("en-US"),
                expired: true,
                hubs: [JSONFeed.Hub(type: "WebSub", url: try IETF.RFC.`3986`.URI("https://example.com/hub"))]
            )

            #expect(String(decoding: try Self.encoder().encode(feed), as: UTF8.self) == document)
            #expect(try JSONDecoder().decode(JSONFeed.Feed.self, from: Data(document.utf8)) == feed)
        }

        @Test
        func `an item with every member is written and read as the specification names them`() throws {
            let document = [
                #"{"attachments":[{"duration_in_seconds":180,"mime_type":"audio/mpeg","size_in_bytes":1,"title":"E","#,
                #""url":"https://example.com/e.mp3"}],"authors":[{"name":"A"}],"#,
                #""banner_image":"https://example.com/b.png","content_html":"<p>H</p>","content_text":"H","#,
                #""date_modified":"2025-01-02T09:30:00+01:00","date_published":"2025-01-01T00:00:00Z","#,
                #""external_url":"https://other.example","id":"1","image":"https://example.com/i.png","language":"en","#,
                #""summary":"S","tags":["x","y"],"title":"T","url":"https://example.com/1"}"#,
            ].joined()
            let item = try JSONFeed.Item(
                id: "1",
                url: try IETF.RFC.`3986`.URI("https://example.com/1"),
                externalURL: try IETF.RFC.`3986`.URI("https://other.example"),
                title: "T",
                contentHTML: "<p>H</p>",
                contentText: "H",
                summary: "S",
                image: try IETF.RFC.`3986`.URI("https://example.com/i.png"),
                bannerImage: try IETF.RFC.`3986`.URI("https://example.com/b.png"),
                datePublished: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_735_689_600),
                dateModified: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_735_806_600, timezoneOffsetSeconds: 3_600),
                authors: ["A"],
                tags: ["x", "y"],
                language: try IETF.RFC.`5646`.Tag("en"),
                attachments: [
                    JSONFeed.Attachment(
                        url: try IETF.RFC.`3986`.URI("https://example.com/e.mp3"),
                        mimeType: .mp3,
                        title: "E",
                        sizeInBytes: 1,
                        durationInSeconds: 180
                    )
                ]
            )

            #expect(String(decoding: try Self.encoder().encode(item), as: UTF8.self) == document)
            #expect(try JSONDecoder().decode(JSONFeed.Item.self, from: Data(document.utf8)) == item)
        }

        @Test
        func `absent members are left out`() throws {
            let feed = JSONFeed.Feed(title: "T", items: [try JSONFeed.Item(id: "1", contentText: "H")])

            #expect(
                String(decoding: try Self.encoder().encode(feed), as: UTF8.self)
                    == #"{"items":[{"content_text":"H","id":"1"}],"title":"T","version":"https://jsonfeed.org/version/1.1"}"#
            )
        }

        @Test
        func `a feed of version 1 is read and stays version 1`() throws {
            let document = #"{"items":[],"title":"T","version":"https://jsonfeed.org/version/1"}"#
            let feed = try JSONDecoder().decode(JSONFeed.Feed.self, from: Data(document.utf8))

            #expect(feed.version == JSONFeed.Feed.legacyVersion)
            #expect(String(decoding: try Self.encoder().encode(feed), as: UTF8.self) == document)
        }

        @Test
        func `a language that is no RFC 5646 tag is read as absent`() throws {
            let document = [
                #"{"version":"https://jsonfeed.org/version/1.1","title":"T","language":"not a tag","#,
                #""items":[{"id":"1","content_text":"H","language":7}]}"#,
            ].joined()
            let feed = try JSONDecoder().decode(JSONFeed.Feed.self, from: Data(document.utf8))

            #expect(feed.title == "T")
            #expect(feed.language == nil)
            #expect(feed.items.first?.contentText == "H")
            #expect(feed.items.first?.language == nil)
        }

        @Test
        func `the largest size and duration survive JSON`() throws {
            let attachment = JSONFeed.Attachment(
                url: try IETF.RFC.`3986`.URI("https://example.com/e.mp3"),
                mimeType: .mp3,
                sizeInBytes: Cardinal(UInt.max),
                durationInSeconds: Cardinal(UInt.max)
            )

            #expect(try JSONDecoder().decode(JSONFeed.Attachment.self, from: JSONEncoder().encode(attachment)) == attachment)
        }

        @Test(arguments: [30, 86_400, -86_400] as [Int64])
        func `a date with an offset RFC 3339 cannot state is written in UTC`(offsetSeconds: Int64) throws {
            let item = try JSONFeed.Item(
                id: "1",
                contentText: "H",
                datePublished: IETF.RFC.`5322`.DateTime(
                    secondsSinceEpoch: 1_735_689_600,
                    timezoneOffsetSeconds: offsetSeconds
                )
            )

            #expect(
                String(decoding: try Self.encoder().encode(item), as: UTF8.self)
                    == #"{"content_text":"H","date_published":"2025-01-01T00:00:00Z","id":"1"}"#
            )
        }

        @Test(
            arguments: [
                ("0000-01-01T00:00:00+23:59", -62_167_305_540),
                ("1969-12-31T23:59:59Z", -1),
                ("9999-12-31T23:59:59-23:59", 253_402_387_139),
            ] as [(String, Int64)]
        )
        func `the first and last dates of RFC 3339 are read`(text: String, seconds: Int64) throws {
            let document = #"{"id":"1","content_text":"H","date_published":"\#(text)"}"#
            let item = try JSONDecoder().decode(JSONFeed.Item.self, from: Data(document.utf8))

            #expect(item.datePublished?.secondsSinceEpoch == seconds)
        }

        @Test
        func `a refused date names its member`() throws {
            let document = #"{"id":"1","content_text":"H","date_modified":"yesterday"}"#
            let decoding = #expect(throws: DecodingError.self) {
                _ = try JSONDecoder().decode(JSONFeed.Item.self, from: Data(document.utf8))
            }
            guard case .dataCorrupted(let read) = decoding else {
                Issue.record("expected corrupted data, got \(String(describing: decoding))")
                return
            }
            #expect(read.codingPath.map(\.stringValue) == ["date_modified"])
            #expect(read.debugDescription == "Expected an RFC 3339 date, got: yesterday")

            let item = try JSONFeed.Item(
                id: "1",
                contentText: "H",
                dateModified: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max)
            )
            let encoding = #expect(throws: EncodingError.self) {
                _ = try JSONEncoder().encode([item])
            }
            guard case .invalidValue(let value, let written) = encoding else {
                Issue.record("expected an invalid value, got \(String(describing: encoding))")
                return
            }
            #expect(value as? IETF.RFC.`5322`.DateTime == item.dateModified)
            #expect(written.codingPath.last?.stringValue == "date_modified")
        }
    }

#endif
