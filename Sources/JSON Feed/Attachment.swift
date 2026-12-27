public import Cardinal
public import IETF_RFC_3986
public import IETF_RFC_9110
import Product_Macro

extension JSONFeed {

    @Memberwise
    @frozen public struct Attachment: Hashable {

        public let url: IETF.RFC.`3986`.URI

        public let mimeType: IETF.RFC.`9110`.MediaType

        @Default(nil)
        public let title: String?

        @Default(nil)
        public let sizeInBytes: Cardinal?

        @Default(nil)
        public let durationInSeconds: Cardinal?

        public init(
            url: IETF.RFC.`3986`.URI,
            mimeType: IETF.RFC.`9110`.MediaType,
            title: String? = nil,
            sizeInBytes: Cardinal? = nil,
            duration: Swift::Duration
        ) throws(JSONFeed.Error) {
            guard duration >= .zero, let seconds = UInt(exactly: duration.attoseconds / 1_000_000_000_000_000_000) else {
                throw .invalidDuration(description: "Expected a duration from 0 to \(UInt.max) seconds, got: \(duration)")
            }

            self.url = url
            self.mimeType = mimeType
            self.title = title
            self.sizeInBytes = sizeInBytes
            self.durationInSeconds = Cardinal(seconds)
        }
    }
}

extension JSONFeed.Attachment {

    public var duration: Swift::Duration? {
        guard let seconds = durationInSeconds else { return nil }
        return .seconds(UInt(seconds))
    }
}
