public import IETF_RFC_4291
public import Ordinal

extension IETF.RFC.`5952` {

    @frozen public struct Compression: Equatable, Hashable {

        private let first: UInt8

        private let length: UInt8

        public init?(_ address: IETF.RFC.`4291`.IPv6.Address) {
            let s = address.segments
            var starts: UInt8 = s.0 == 0 ? 1 : 0
            starts |= s.1 == 0 ? 1 << 1 : 0
            starts |= s.2 == 0 ? 1 << 2 : 0
            starts |= s.3 == 0 ? 1 << 3 : 0
            starts |= s.4 == 0 ? 1 << 4 : 0
            starts |= s.5 == 0 ? 1 << 5 : 0
            starts |= s.6 == 0 ? 1 << 6 : 0
            starts |= s.7 == 0 ? 1 << 7 : 0

            var longest: UInt8 = 1
            for count: UInt8 in 2...8 {
                let longer = starts & starts >> 1
                guard longer != 0 else { break }
                starts = longer
                longest = count
            }

            guard longest > 1 else { return nil }

            self.first = UInt8(starts.trailingZeroBitCount)
            self.length = longest
        }
    }
}

extension IETF.RFC.`5952`.Compression {

    public var start: Int { Int(first) }

    public var count: Int { Int(length) }

    public var range: Range<Int> { start..<(start + count) }

    public var end: Int { start + count }

    public func contains(_ field: Ordinal) -> Bool {
        guard let field = Int(exactly: field) else { return false }
        return range.contains(field)
    }
}
