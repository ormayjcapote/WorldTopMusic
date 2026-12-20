// swift-tools-version: 5.8
import PackageDescription

let package = Package(
    name: "WorldTop10Music",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "WorldTop10Music", targets: ["WorldTop10Music"])
    ],
    targets: [
        .executableTarget(
            name: "WorldTop10Music",
            path: "Sources/WorldTop10Music"
        )
    ]
)
