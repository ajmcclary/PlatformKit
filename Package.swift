// swift-tools-version: 6.3
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .enableExperimentalFeature("StrictConcurrency"),
]

let package = Package(
    name: "PlatformKit",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .visionOS(.v2),
        .tvOS(.v26),
    ],
    products: [
        .library(name: "PlatformKit", targets: ["PlatformKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-dependencies", from: "1.17.1"),
        .package(url: "https://github.com/pointfreeco/swift-issue-reporting", from: "2.1.0"),
        .package(url: "https://github.com/swiftlang/swift-docc-plugin", from: "1.5.0"),
    ],
    targets: [
        .target(
            name: "PlatformKit",
            dependencies: [
                .product(name: "Dependencies", package: "swift-dependencies"),
                .product(name: "DependenciesMacros", package: "swift-dependencies"),
                // `ClipboardClient.testValue` calls `unimplemented`, which IssueReporting defines.
                // A product that is linked dynamically needs the dependency named, not only
                // re-exported by Dependencies.
                .product(name: "IssueReporting", package: "swift-issue-reporting"),
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "PlatformKitTests",
            dependencies: [
                "PlatformKit",
                .product(name: "Dependencies", package: "swift-dependencies"),
            ],
            swiftSettings: swiftSettings
        ),
    ]
)
