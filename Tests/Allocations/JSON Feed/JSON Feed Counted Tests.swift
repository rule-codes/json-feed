#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import IETF_RFC_3986
    import IETF_RFC_9110
    import JSON_Feed
    import Testing

    extension Allocations {
        static func address() throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
            try IETF.RFC.`3986`.URI("https://example.com/a.mp3")
        }

        static func audio() throws -> IETF.RFC.`9110`.MediaType {
            try IETF.RFC.`9110`.MediaType("audio/mpeg")
        }

        @Test
        func `JSONFeed.Attachment.init(url:mimeType:title:sizeInBytes:durationInSeconds:)`() throws {
            let url = try Self.address()
            let mimeType = try Self.audio()
            Self.record("JSONFeed.Attachment.init(url:mimeType:title:sizeInBytes:durationInSeconds:)", expected: 0) {
                Benchmark.consume(
                    JSONFeed.Attachment(
                        url: url,
                        mimeType: mimeType,
                        title: "A",
                        sizeInBytes: Cardinal(UInt(1)),
                        durationInSeconds: Cardinal(UInt(180))
                    )
                )
            }
        }

        @Test
        func `JSONFeed.Attachment.init(url:mimeType:title:sizeInBytes:duration:)`() throws {
            let url = try Self.address()
            let mimeType = try Self.audio()
            Self.record("JSONFeed.Attachment.init(url:mimeType:title:sizeInBytes:duration:)", expected: 0) {
                do {
                    Benchmark.consume(
                        try JSONFeed.Attachment(
                            url: url,
                            mimeType: mimeType,
                            title: "A",
                            sizeInBytes: Cardinal(UInt(1)),
                            duration: .seconds(180)
                        )
                    )
                } catch {}
            }
        }

        @Test
        func `JSONFeed.Attachment.duration`() throws {
            let attachment = JSONFeed.Attachment(
                url: try Self.address(),
                mimeType: try Self.audio(),
                durationInSeconds: Cardinal(UInt(180))
            )
            Self.record("JSONFeed.Attachment.duration", expected: 0) {
                Benchmark.consume(attachment.duration)
            }
        }

        @Test
        func `JSONFeed.Hub.init(type:url:)`() throws {
            let url = try Self.address()
            Self.record("JSONFeed.Hub.init(type:url:)", expected: 0) {
                Benchmark.consume(JSONFeed.Hub(type: "WebSub", url: url))
            }
        }
    }
#endif
