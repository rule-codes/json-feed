import Cardinal
import IANA_Media_Types
import IETF_RFC_3986
import IETF_RFC_5322
import IETF_RFC_5646
import IETF_RFC_9110
import JSON_Feed
import Testing

@Suite
struct `JSONFeed Tests` {

    @Test
    func `a feed carries the JSON Feed 1.1 version`() throws {
        let feed = JSONFeed.Feed(title: "Test Feed")

        #expect(feed.version == "https://jsonfeed.org/version/1.1")
        #expect(feed.title == "Test Feed")
        #expect(feed.items.isEmpty)
    }

    @Test
    func `a feed carries every optional element`() throws {
        let feed = JSONFeed.Feed(
            title: "My Test Feed",
            homePageURL: try IETF.RFC.`3986`.URI("https://example.com"),
            feedURL: try IETF.RFC.`3986`.URI("https://example.com/feed.json"),
            description: "A test feed",
            userComment: "This is a test",
            nextURL: try IETF.RFC.`3986`.URI("https://example.com/feed/2.json"),
            icon: try IETF.RFC.`3986`.URI("https://example.com/icon.png"),
            favicon: try IETF.RFC.`3986`.URI("https://example.com/favicon.ico"),
            authors: [
                JSONFeed.Author(
                    name: "John Doe",
                    url: try IETF.RFC.`3986`.URI("https://johndoe.com"),
                    avatar: try IETF.RFC.`3986`.URI("https://johndoe.com/avatar.jpg")
                )
            ],
            language: try IETF.RFC.`5646`.Tag("en-US"),
            expired: false,
            hubs: [
                JSONFeed.Hub(
                    type: "WebSub",
                    url: try IETF.RFC.`3986`.URI("https://example.com/hub")
                )
            ]
        )

        #expect(feed.homePageURL?.value == "https://example.com")
        #expect(feed.feedURL?.value == "https://example.com/feed.json")
        #expect(feed.description == "A test feed")
        #expect(feed.userComment == "This is a test")
        #expect(feed.language?.value == "en-US")
        #expect(feed.expired == false)
        #expect(feed.authors?.count == 1)
        #expect(feed.hubs?.count == 1)
    }

    @Test
    func `an item carries HTML content`() throws {
        let item = try JSONFeed.Item(
            id: "1",
            url: try IETF.RFC.`3986`.URI("https://example.com/post1"),
            title: "Test Post",
            contentHTML: "<p>Hello, world!</p>"
        )

        #expect(item.id == "1")
        #expect(item.title == "Test Post")
        #expect(item.contentHTML == "<p>Hello, world!</p>")
        #expect(item.contentText == nil)
    }

    @Test
    func `an item carries text content`() throws {
        let item = try JSONFeed.Item(
            id: "2",
            title: "Plain Text Post",
            contentText: "Hello, world!"
        )

        #expect(item.id == "2")
        #expect(item.contentText == "Hello, world!")
        #expect(item.contentHTML == nil)
    }

    @Test
    func `an item carries both HTML and text content`() throws {
        let item = try JSONFeed.Item(
            id: "3",
            contentHTML: "<p>HTML version</p>",
            contentText: "Text version"
        )

        #expect(item.contentHTML == "<p>HTML version</p>")
        #expect(item.contentText == "Text version")
    }

    @Test
    func `an item without content is rejected`() {
        #expect(throws: JSONFeed.Error.self) {
            _ = try JSONFeed.Item(
                id: "4",
                title: "No Content"
            )
        }
    }

    @Test
    func `an item carries every optional element`() throws {
        let date = try IETF.RFC.`5322`.DateTime(year: 2025, month: 1, day: 1)
        let item = try JSONFeed.Item(
            id: "5",
            url: try IETF.RFC.`3986`.URI("https://example.com/post5"),
            externalURL: try IETF.RFC.`3986`.URI("https://external.com/reference"),
            title: "Complete Post",
            contentHTML: "<p>Content</p>",
            contentText: "Content",
            summary: "A summary",
            image: try IETF.RFC.`3986`.URI("https://example.com/image.jpg"),
            bannerImage: try IETF.RFC.`3986`.URI("https://example.com/banner.jpg"),
            datePublished: date,
            dateModified: date,
            authors: [
                JSONFeed.Author(name: "Jane Doe")
            ],
            tags: ["test", "example"],
            language: try IETF.RFC.`5646`.Tag("en"),
            attachments: [
                JSONFeed.Attachment(
                    url: try IETF.RFC.`3986`.URI("https://example.com/file.mp3"),
                    mimeType: .mp3,
                    title: "Audio File",
                    sizeInBytes: 1_024_000,
                    durationInSeconds: 180
                )
            ]
        )

        #expect(item.externalURL?.value == "https://external.com/reference")
        #expect(item.summary == "A summary")
        #expect(item.image != nil)
        #expect(item.bannerImage != nil)
        #expect(item.datePublished == date)
        #expect(item.dateModified == date)
        #expect(item.authors?.count == 1)
        #expect(item.tags?.count == 2)
        #expect(item.language?.value == "en")
        #expect(item.attachments?.count == 1)
    }

    @Test
    func `an author names a person and their pages`() throws {
        let author = JSONFeed.Author(
            name: "Test Author",
            url: try IETF.RFC.`3986`.URI("https://author.com"),
            avatar: try IETF.RFC.`3986`.URI("https://author.com/avatar.jpg")
        )

        #expect(author.name == "Test Author")
        #expect(author.url?.value == "https://author.com")
        #expect(author.avatar?.value == "https://author.com/avatar.jpg")
    }

    @Test
    func `an author is expressible by a string literal`() {
        let author: JSONFeed.Author = "Test Author"

        #expect(author.name == "Test Author")
        #expect(author.url == nil)
    }

    @Test
    func `an attachment describes an enclosed file`() throws {
        let attachment = JSONFeed.Attachment(
            url: try IETF.RFC.`3986`.URI("https://example.com/video.mp4"),
            mimeType: .mp4,
            title: "Video",
            sizeInBytes: 5_242_880,
            durationInSeconds: 300
        )

        #expect(attachment.url.value == "https://example.com/video.mp4")
        #expect(attachment.mimeType.description == "video/mp4")
        #expect(attachment.title == "Video")
        #expect(attachment.sizeInBytes == 5_242_880)
        #expect(attachment.durationInSeconds == 300)
    }

    @Test
    func `an attachment states its duration as a Duration`() throws {
        let attachment = try JSONFeed.Attachment(
            url: try IETF.RFC.`3986`.URI("https://example.com/audio.mp3"),
            mimeType: .mp3,
            title: "Audio",
            sizeInBytes: 5,
            duration: .seconds(300)
        )

        #expect(attachment.url.value == "https://example.com/audio.mp3")
        #expect(attachment.mimeType == .mp3)
        #expect(attachment.title == "Audio")
        #expect(attachment.sizeInBytes == 5)
        #expect(attachment.durationInSeconds == 300)
        #expect(attachment.duration == Swift::Duration.seconds(300))
    }

    @Test
    func `an attachment without a stated duration has none`() throws {
        let attachment = JSONFeed.Attachment(
            url: try IETF.RFC.`3986`.URI("https://example.com/audio.mp3"),
            mimeType: .mp3
        )

        #expect(attachment.duration == nil)
    }

    @Test(arguments: [
        (Swift::Duration.zero, UInt.zero),
        (.milliseconds(999), 0),
        (.milliseconds(1_999), 1),
        (.seconds(Int.max), UInt(Int.max)),
        (.seconds(UInt.max), UInt.max),
    ])
    func `an attachment keeps the whole seconds of a duration`(duration: Swift::Duration, seconds: UInt) throws {
        let attachment = try JSONFeed.Attachment(
            url: try IETF.RFC.`3986`.URI("https://example.com/audio.mp3"),
            mimeType: .mp3,
            duration: duration
        )

        #expect(attachment.durationInSeconds == Cardinal(seconds))
        #expect(attachment.duration == .seconds(seconds))
    }

    @Test(arguments: [
        Swift::Duration.nanoseconds(-1),
        .seconds(-300),
        .seconds(UInt.max) + .seconds(1),
    ])
    func `an attachment refuses a duration below zero or past the largest count`(duration: Swift::Duration) throws {
        let url = try IETF.RFC.`3986`.URI("https://example.com/audio.mp3")

        #expect(
            throws: JSONFeed.Error.invalidDuration(
                description: "Expected a duration from 0 to \(UInt.max) seconds, got: \(duration)"
            )
        ) {
            _ = try JSONFeed.Attachment(url: url, mimeType: .mp3, duration: duration)
        }
    }

    @Test
    func `a hub names a push protocol and endpoint`() throws {
        let hub = JSONFeed.Hub(
            type: "WebSub",
            url: try IETF.RFC.`3986`.URI("https://hub.example.com")
        )

        #expect(hub.type == "WebSub")
        #expect(hub.url.value == "https://hub.example.com")
    }
}
