#if Coder
    import ASCII
    import IETF_RFC_5952
    import IETF_RFC_4291
    import Serializer
    import Testing

    extension IETF.RFC.`5952`.Canonical {
        @Suite struct Test {}
    }

    extension IETF.RFC.`5952`.Canonical.Test {

        static func text(_ address: IETF.RFC.`4291`.IPv6.Address) -> String {
            var codes: [ASCII.Code] = []
            IETF.RFC.`5952`.Canonical().serialize(address, into: &codes)

            return String(decoding: codes.map(\.underlying), as: UTF8.self)
        }

        @Test
        func `leading zeros in a field are suppressed`() {
            #expect(Self.text(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1)) == "2001:db8::1")
        }

        @Test
        func `the longest run of zero fields becomes a double colon`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 1, 0, 1)) == "2001:db8::1:0:1"
            )
        }

        @Test
        func `a single zero field is written out`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 1, 0, 2, 0, 3))
                    == "2001:db8:0:1:0:2:0:3"
            )
        }

        @Test
        func `the first of two equally long runs is compressed`() {
            #expect(Self.text(IETF.RFC.`4291`.IPv6.Address(0x2001, 0, 0, 1, 0, 0, 1, 1)) == "2001::1:0:0:1:1")
        }

        @Test
        func `hexadecimal digits are lowercase`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0x0abc, 0x0def, 0, 0, 0, 1))
                    == "2001:db8:abc:def::1"
            )
        }

        @Test
        func `every hexadecimal digit is written, a zero inside a field included`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0x1234, 0x5678, 0x9abc, 0xdef0, 0x0010, 0x0a00, 0x1001, 0x000f))
                    == "1234:5678:9abc:def0:10:a00:1001:f"
            )
        }

        @Test
        func `the bytes of an embedded IPv4 address have one to three decimal digits`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0xffff, 0x090a, 0x6364)) == "::ffff:9.10.99.100"
            )
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0xffff, 0xffc8, 0x6d00)) == "::ffff:255.200.109.0"
            )
        }

        @Test
        func `the unspecified address is a bare double colon`() {
            #expect(Self.text(.unspecified) == "::")
        }

        @Test
        func `the loopback address is a double colon and one`() {
            #expect(Self.text(.loopback) == "::1")
        }

        @Test
        func `an IPv4-mapped address ends in dotted-decimal, RFC 5952 section 5`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0xffff, 0xc000, 0x0201))
                    == "::ffff:192.0.2.1"
            )
        }

        @Test
        func `an IPv4-mapped unspecified IPv4 address ends in dotted-decimal`() {
            #expect(Self.text(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0xffff, 0, 0)) == "::ffff:0.0.0.0")
        }

        @Test
        func `an IPv4-translated address ends in dotted-decimal, RFC 5952 section 5`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0xffff, 0, 0xc000, 0x0201))
                    == "::ffff:0:192.0.2.1"
            )
        }

        @Test
        func `an address outside the well-known IPv4 prefixes keeps hexadecimal fields`() {
            #expect(Self.text(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0, 0xc000, 0x0201)) == "::c000:201")
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0x64, 0xff9b, 0, 0, 0, 0xffff, 0xc000, 0x0201))
                    == "64:ff9b::ffff:c000:201"
            )
        }

        @Test
        func `a run at the start of the address is compressed`() {
            #expect(Self.text(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 1, 2, 3, 4, 5)) == "::1:2:3:4:5")
        }

        @Test
        func `a run at the end of the address is compressed`() {
            #expect(Self.text(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 1, 2, 0, 0, 0, 0)) == "2001:db8:1:2::")
        }

        @Test
        func `an address without zero fields is written in full`() {
            #expect(
                Self.text(IETF.RFC.`4291`.IPv6.Address(0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff))
                    == "ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff"
            )
        }

        @Test
        func `the canonical serializer is reachable through the serializer namespace`() {
            var codes: [ASCII.Code] = []
            let serializer: IETF.RFC.`5952`.Canonical = .canonical
            serializer.serialize(.loopback, into: &codes)

            #expect(String(decoding: codes.map(\.underlying), as: UTF8.self) == "::1")
        }
    }
#endif
