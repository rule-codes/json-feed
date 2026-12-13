#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import JSON_Feed
    import JSON_Feed_Foundation_Integration
    import Testing

    extension Allocations {
        static let documents = (
            attachment: Data(#"{"url":"https://example.com/a.mp3","mime_type":"audio/mpeg"}"#.utf8),
            author: Data(#"{"name":"A"}"#.utf8),
            hub: Data(#"{"type":"WebSub","url":"https://example.com/hub"}"#.utf8),
            item: Data(#"{"id":"1","content_text":"T"}"#.utf8),
            feed: Data(#"{"version":"https://jsonfeed.org/version/1.1","title":"T","items":[]}"#.utf8)
        )

        static func decoding<Value: Decodable>(_ call: String, _ type: Value.Type, _ data: Data, expected: UInt) {
            let decoder = JSONDecoder()
            Self.record(call, expected: expected) {
                do {
                    Benchmark.consume(try decoder.decode(type, from: data))
                } catch {}
            }
        }

        static func encoding<Value: Encodable>(_ call: String, _ value: Value?, expected: UInt) {
            let encoder = JSONEncoder()
            Self.record(call, expected: expected) {
                do {
                    Benchmark.consume(try encoder.encode(value))
                } catch {}
            }
        }

        @Test
        func `JSONFeed.Attachment.init(from:)`() {
            Self.decoding("JSONFeed.Attachment.init(from:)", JSONFeed.Attachment.self, Self.documents.attachment, expected: 33)
        }

        @Test
        func `JSONFeed.Attachment.encode(to:)`() throws {
            let value = try JSONDecoder().decode(JSONFeed.Attachment.self, from: Self.documents.attachment)
            Self.encoding("JSONFeed.Attachment.encode(to:)", value, expected: 13)
        }

        @Test
        func `JSONFeed.Author.init(from:)`() {
            Self.decoding("JSONFeed.Author.init(from:)", JSONFeed.Author.self, Self.documents.author, expected: 10)
        }

        @Test
        func `JSONFeed.Author.encode(to:)`() throws {
            let value = try JSONDecoder().decode(JSONFeed.Author.self, from: Self.documents.author)
            Self.encoding("JSONFeed.Author.encode(to:)", value, expected: 9)
        }

        @Test
        func `JSONFeed.Hub.init(from:)`() {
            Self.decoding("JSONFeed.Hub.init(from:)", JSONFeed.Hub.self, Self.documents.hub, expected: 27)
        }

        @Test
        func `JSONFeed.Hub.encode(to:)`() throws {
            let value = try JSONDecoder().decode(JSONFeed.Hub.self, from: Self.documents.hub)
            Self.encoding("JSONFeed.Hub.encode(to:)", value, expected: 11)
        }

        @Test
        func `JSONFeed.Item.init(from:)`() {
            Self.decoding("JSONFeed.Item.init(from:)", JSONFeed.Item.self, Self.documents.item, expected: 11)
        }

        @Test
        func `JSONFeed.Item.encode(to:)`() throws {
            let value = try JSONDecoder().decode(JSONFeed.Item.self, from: Self.documents.item)
            Self.encoding("JSONFeed.Item.encode(to:)", value, expected: 10)
        }

        @Test
        func `JSONFeed.Feed.init(from:)`() {
            Self.decoding("JSONFeed.Feed.init(from:)", JSONFeed.Feed.self, Self.documents.feed, expected: 32)
        }

        @Test
        func `JSONFeed.Feed.encode(to:)`() throws {
            let value = try JSONDecoder().decode(JSONFeed.Feed.self, from: Self.documents.feed)
            Self.encoding("JSONFeed.Feed.encode(to:)", value, expected: 14)
        }
    }
#endif
