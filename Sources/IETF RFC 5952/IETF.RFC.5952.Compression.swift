public import IETF_RFC_4291
public import Ordinal

extension IETF.RFC.`5952` {

    public struct Compression: Equatable, Hashable {

        public let start: Int

        public let count: Int

        public init?(_ address: IETF.RFC.`4291`.IPv6.Address) {
            let s = address.segments
            let segments: [UInt16] = [s.0, s.1, s.2, s.3, s.4, s.5, s.6, s.7]

            var longest: (start: Int, count: Int)?
            var current: (start: Int, count: Int)?

            for (index, segment) in segments.enumerated() {
                guard segment == 0 else {
                    current = nil
                    continue
                }

                let run = current.map { (start: $0.start, count: $0.count + 1) } ?? (start: index, count: 1)
                current = run

                if run.count > (longest?.count ?? 1) {
                    longest = run
                }
            }

            guard let longest else { return nil }

            self.start = longest.start
            self.count = longest.count
        }
    }
}

extension IETF.RFC.`5952`.Compression {

    public var range: Range<Int> { start..<(start + count) }

    public var end: Int { start + count }

    /// Whether the field at `field`, counted from 0, is one of the compressed fields.
    public func contains(_ field: Ordinal) -> Bool {
        guard let field = Int(exactly: field) else { return false }
        return range.contains(field)
    }

    @available(*, deprecated, message: "rewrite: contains(Ordinal(UInt(bitPattern: $0)))")
    @_disfavoredOverload
    public func contains(_ index: Int) -> Bool { range.contains(index) }
}
