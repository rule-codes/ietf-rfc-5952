#if Coder
    public import ASCII
    public import IETF_RFC_4291
    public import Serializer

    extension IETF.RFC.`5952` {

        @frozen public struct Canonical: Serializer::Serializing {

            public init() {}
        }
    }

    extension IETF.RFC.`5952`.Canonical {
        public typealias Output = IETF.RFC.`4291`.IPv6.Address
        public typealias Buffer = [ASCII.Code]
        public typealias Failure = Never

        public borrowing func serialize(
            _ address: IETF.RFC.`4291`.IPv6.Address,
            into buffer: inout [ASCII.Code]
        ) {
            buffer.reserveCapacity(45)
            Self.write(address) { buffer.append($0) }
        }

        public static func write(
            _ address: IETF.RFC.`4291`.IPv6.Address,
            _ append: (ASCII.Code) -> Void
        ) {
            let s = address.segments
            let compression = IETF.RFC.`5952`.Compression(address)

            let embedsIPv4 =
                s.0 == 0 && s.1 == 0 && s.2 == 0 && s.3 == 0
                && ((s.4 == 0 && s.5 == 0xffff) || (s.4 == 0xffff && s.5 == 0))
            let hexadecimalCount = embedsIPv4 ? 6 : 8

            func segment(_ index: Int) -> UInt16 {
                switch index {
                case 0: s.0
                case 1: s.1
                case 2: s.2
                case 3: s.3
                case 4: s.4
                case 5: s.5
                case 6: s.6
                default: s.7
                }
            }

            func hexadecimal(_ value: UInt16) {
                var started = false
                var shift: UInt16 = 12
                while true {
                    let nibble = UInt8((value >> shift) & 0xF)
                    if started || nibble != 0 || shift == 0 {
                        started = true
                        append(
                            nibble < 10
                                ? ASCII.Code(ASCII.Code.`0`.underlying &+ nibble)
                                : ASCII.Code(ASCII.Code.a.underlying &+ (nibble &- 10))
                        )
                    }
                    if shift == 0 { break }
                    shift &-= 4
                }
            }

            func decimal(_ value: UInt16) {
                if value >= 100 {
                    append(ASCII.Code(ASCII.Code.`0`.underlying &+ UInt8(value / 100)))
                }
                if value >= 10 {
                    append(ASCII.Code(ASCII.Code.`0`.underlying &+ UInt8((value / 10) % 10)))
                }
                append(ASCII.Code(ASCII.Code.`0`.underlying &+ UInt8(value % 10)))
            }

            var index = 0
            while index < hexadecimalCount {
                if let compression, index == compression.start {
                    append(ASCII.Code.colon)
                    append(ASCII.Code.colon)
                    index = compression.end
                    continue
                }

                if index > 0, compression?.end != index {
                    append(ASCII.Code.colon)
                }

                hexadecimal(segment(index))
                index += 1
            }

            guard embedsIPv4 else { return }

            if compression?.end != hexadecimalCount {
                append(ASCII.Code.colon)
            }

            decimal(s.6 >> 8)
            append(ASCII.Code.period)
            decimal(s.6 & 0xff)
            append(ASCII.Code.period)
            decimal(s.7 >> 8)
            append(ASCII.Code.period)
            decimal(s.7 & 0xff)
        }
    }

    extension Serializer::Serializing where Self == IETF.RFC.`5952`.Canonical {

        public static var canonical: IETF.RFC.`5952`.Canonical { .init() }
    }

    extension IETF.RFC.`5952`.Canonical: Swift.Equatable {}
    extension IETF.RFC.`5952`.Canonical: Swift.Hashable {}
#endif
