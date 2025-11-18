// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EncryptedNotes",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .macCatalyst(.v17)
    ],
    products: [
        .library(
            name: "EncryptedNotes",
            targets: ["EncryptedNotes"]
        ),
    ],
    dependencies: [
        // Add MarkdownUI for rendering markdown
        .package(url: "https://github.com/gonzalezreal/swift-markdown-ui", from: "2.0.0"),
    ],
    targets: [
        .target(
            name: "EncryptedNotes",
            dependencies: [
                .product(name: "MarkdownUI", package: "swift-markdown-ui")
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "EncryptedNotesTests",
            dependencies: ["EncryptedNotes"]
        ),
    ]
)
