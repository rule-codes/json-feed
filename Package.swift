// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "json-feed",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "JSON Feed",
            targets: ["JSON Feed"]
        ),
        .library(
            name: "JSON Feed Foundation Integration",
            targets: ["JSON Feed Foundation Integration"]
        ),
    ],
    traits: [
        .trait(
            name: "Foundation",
            description: "Codable conformances of the JSON Feed types (JSON Feed Foundation Integration)"
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5646", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/iana-media-types", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "JSON Feed",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "JSON Feed Foundation Integration",
            dependencies: [
                .target(name: "JSON Feed"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Foundation"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["Foundation"])),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339", condition: .when(traits: ["Foundation"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Foundation"])),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["Foundation"])),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646", condition: .when(traits: ["Foundation"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["Foundation"])),
                .product(
                    name: "IETF RFC 3986 Foundation Integration",
                    package: "ietf-rfc-3986",
                    condition: .when(traits: ["Foundation"])
                ),
                .product(
                    name: "IETF RFC 5322 Foundation Integration",
                    package: "ietf-rfc-5322",
                    condition: .when(traits: ["Foundation"])
                ),
            ]
        ),
        .testTarget(
            name: "JSON Feed Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "JSON Feed"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "IANA Media Types", package: "iana-media-types"),
            ]
        ),
        .testTarget(
            name: "JSON Feed Foundation Integration Tests",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "JSON Feed"),
                .target(name: "JSON Feed Foundation Integration"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "IANA Media Types", package: "iana-media-types"),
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
