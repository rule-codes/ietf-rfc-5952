import IETF_RFC_4291
import IETF_RFC_5952
import Testing

extension IETF.RFC.`5952`.Compression {
    @Suite struct Test {}
}

extension IETF.RFC.`5952`.Compression.Test {

    @Test
    func `the longest run of zero fields is compressed`() {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 1, 0, 1)

        #expect(IETF.RFC.`5952`.Compression(address) == IETF.RFC.`5952`.Compression(address))
        #expect(IETF.RFC.`5952`.Compression(address)?.start == 2)
        #expect(IETF.RFC.`5952`.Compression(address)?.count == 3)
    }

    @Test
    func `a single zero field is never compressed`() {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 1, 0, 2, 0, 3)

        #expect(IETF.RFC.`5952`.Compression(address) == nil)
    }

    @Test
    func `the first of two equally long runs wins`() {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0, 0, 1, 0, 0, 1, 1)

        #expect(IETF.RFC.`5952`.Compression(address)?.start == 1)
        #expect(IETF.RFC.`5952`.Compression(address)?.count == 2)
    }

    @Test
    func `an address without zero fields compresses nothing`() {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 1, 2, 3, 4, 5, 6)

        #expect(IETF.RFC.`5952`.Compression(address) == nil)
    }

    @Test
    func `the unspecified address compresses every field`() {
        let compression = IETF.RFC.`5952`.Compression(.unspecified)

        #expect(compression?.start == 0)
        #expect(compression?.count == 8)
    }

    @Test
    func `the loopback address compresses the leading seven fields`() {
        let compression = IETF.RFC.`5952`.Compression(.loopback)

        #expect(compression?.start == 0)
        #expect(compression?.count == 7)
    }

    @Test
    func `a run at the end of the address is compressed`() {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 1, 2, 0, 0, 0, 0)

        #expect(IETF.RFC.`5952`.Compression(address)?.start == 4)
        #expect(IETF.RFC.`5952`.Compression(address)?.count == 4)
    }
}

extension IETF.RFC.`5952`.Compression.Test {

    @Test
    func `the range covers exactly the compressed fields`() throws {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1)
        let compression = try #require(IETF.RFC.`5952`.Compression(address))

        #expect(compression.range == 2..<7)
        #expect(compression.end == 7)
        #expect(compression.contains(2))
        #expect(compression.contains(6))
        #expect(!compression.contains(7))
        #expect(!compression.contains(1))
        #expect(!compression.contains(Ordinal(UInt.max)))
    }
}

extension IETF.RFC.`5952`.Compression.Test {

    @Test
    func `every pattern of zero fields compresses its first longest run of two or more`() {
        for pattern in UInt8.min...UInt8.max {
            let fields = (0..<8).map { UInt16(pattern >> $0 & 1) }
            let address = IETF.RFC.`4291`.IPv6.Address(
                fields[0],
                fields[1],
                fields[2],
                fields[3],
                fields[4],
                fields[5],
                fields[6],
                fields[7]
            )
            let runs = fields.indices.map { start in fields[start...].prefix { $0 == 0 }.count }
            let longest = runs.max() ?? 0
            let expected = longest > 1 ? runs.firstIndex(of: longest).map { $0..<($0 + longest) } : nil

            let compression = IETF.RFC.`5952`.Compression(address)

            #expect(compression?.range == expected)
            #expect(compression?.start == expected?.lowerBound)
            #expect(compression?.count == expected?.count)
            #expect(compression?.end == expected?.upperBound)
        }
    }
}
