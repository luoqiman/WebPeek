// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "WebPeek",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "WebPeek", targets: ["WebPeek"])
    ],
    targets: [
        .executableTarget(
            name: "WebPeek",
            resources: [.process("../../Resources")],
            swiftSettings: [.swiftLanguageMode(.v5)],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("WebKit")
            ]
        ),
        .testTarget(
            name: "WebPeekTests",
            dependencies: ["WebPeek"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
