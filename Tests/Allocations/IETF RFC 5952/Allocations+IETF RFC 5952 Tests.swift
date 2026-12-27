#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import IETF_RFC_4291
    import IETF_RFC_5952
    import Ordinal
    import Serializer
    import Testing

    extension Allocations {
        @Test
        func `IETF RFC 5952 counted by hand`() {
            let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 1, 0, 0, 1)
            let compression = IETF.RFC.`5952`.Compression(address)
            Self.record("IETF.RFC.`5952`.Compression.init(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`5952`.Compression(address))
            }
            Self.record("IETF.RFC.`5952`.Compression.start", expected: 0) { Benchmark.consume(compression?.start) }
            Self.record("IETF.RFC.`5952`.Compression.count", expected: 0) { Benchmark.consume(compression?.count) }
            Self.record("IETF.RFC.`5952`.Compression.range", expected: 0) { Benchmark.consume(compression?.range) }
            Self.record("IETF.RFC.`5952`.Compression.end", expected: 0) { Benchmark.consume(compression?.end) }
            Self.record("IETF.RFC.`5952`.Compression.contains(_:)", expected: 0) {
                Benchmark.consume(compression?.contains(Ordinal(3)))
            }
        }

        @Test
        func `IETF RFC 5952 canonical text counted by hand`() {
            typealias Canonical = IETF.RFC.`5952`.Canonical
            let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 1, 0, 0, 1)
            let mapped = IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0xffff, 0xc000, 0x0201)
            var codes: [ASCII.Code] = []
            codes.reserveCapacity(64)
            Self.record("IETF.RFC.`5952`.Canonical.serialize(_:into:)", expected: 0) {
                codes.removeAll(keepingCapacity: true)
                Canonical().serialize(address, into: &codes)
                Canonical().serialize(mapped, into: &codes)
                Benchmark.consume(codes.count)
            }
            Self.record("IETF.RFC.`5952`.Canonical.write(_:_:)", expected: 0) {
                var count = 0
                Canonical.write(address) { _ in count += 1 }
                Canonical.write(mapped) { _ in count += 1 }
                Benchmark.consume(count)
            }
            Self.record("Serializer::Serializing.canonical", expected: 0) {
                let serializer: Canonical = .canonical
                Benchmark.consume(serializer)
            }
        }
    }
#endif
