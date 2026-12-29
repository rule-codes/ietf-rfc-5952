# ietf-rfc-5952

An independent implementation of IETF RFC 5952. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need the one canonical text form of an IPv6 address, for display, logs or comparing addresses as text.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5952", branch: "main")`
- `.product(name: "IETF RFC 5952", package: "ietf-rfc-5952")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 5952` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5952

- `IETF.RFC.5952` (enum)
- `IETF.RFC.5952.Canonical` (struct)
- `IETF.RFC.5952.Canonical.Buffer` (typealias)
- `IETF.RFC.5952.Canonical.Failure` (typealias)
- `IETF.RFC.5952.Canonical.Output` (typealias)
- `IETF.RFC.5952.Compression` (struct)
