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
        ) {
            self.url = url
            self.mimeType = mimeType
            self.title = title
            self.sizeInBytes = sizeInBytes
            self.durationInSeconds = Cardinal(UInt(clamping: duration.components.seconds))
        }
    }
}

extension JSONFeed.Attachment {

    public var duration: Swift::Duration? {
        guard let seconds = durationInSeconds else { return nil }
        return .seconds(Int(clamping: seconds))
    }
}
