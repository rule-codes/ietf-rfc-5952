#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_4291
    import IETF_RFC_5952
    import Ordinal
    import Testing

    extension Allocations {
        @Test
        func `IETF RFC 5952 counted by hand`() {
            let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 1, 0, 0, 1)
            let compression = IETF.RFC.`5952`.Compression(address)
            Self.record("IETF.RFC.`5952`.Compression.init(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`5952`.Compression(address))
            }
            Self.record("IETF.RFC.`5952`.Compression.range", expected: 0) { Benchmark.consume(compression?.range) }
            Self.record("IETF.RFC.`5952`.Compression.end", expected: 0) { Benchmark.consume(compression?.end) }
            Self.record("IETF.RFC.`5952`.Compression.contains(_:)", expected: 0) {
                Benchmark.consume(compression?.contains(Ordinal(3)))
            }
        }
    }
#endif
