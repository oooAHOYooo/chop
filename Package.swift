// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CHOP",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "CHOP",
            path: "Sources/CHOP"
        )
    ]
)
