#if Foundation

    import Cardinal
    import IANA_Media_Types
    import Foundation
    import JSON_Feed
    import JSON_Feed_Foundation_Integration
    import IETF_RFC_5322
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
                JSONFeed.Attachment(url: url, mimeType: .mp3, sizeInBytes: Cardinal(UInt(2)), duration: .seconds(90)),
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
            let attachment = JSONFeed.Attachment(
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
    }

#endif
