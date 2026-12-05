// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ietf-rfc-5952",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 5952", targets: ["IETF RFC 5952"])
    ],
    traits: [
        .trait(name: "Coder", description: "Wire coders for RFC 5952 types")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-4291",
            branch: "main",
            traits: ["Coder"]
        ),
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main",
            traits: [
                .trait(name: "Parser", condition: .when(traits: ["Coder"])),
                .trait(name: "Serializer", condition: .when(traits: ["Coder"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 5952",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "Serializer", package: "serializer"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5952 Tests",
            dependencies: [
                .target(name: "IETF RFC 5952"),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Serializer", package: "serializer"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
