#if Foundation

    import IETF_RFC_5646

    extension KeyedDecodingContainer {

        func language(forKey key: Key) -> IETF.RFC.`5646`.Tag? {
            do {
                return try decodeIfPresent(IETF.RFC.`5646`.Tag.self, forKey: key)
            } catch {
                return nil
            }
        }
    }

#endif
