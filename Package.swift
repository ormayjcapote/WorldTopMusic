// swift-tools-version: 5.8
import PackageDescription

let package = Package(
    name: "WorldTopMusic",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "WorldTopMusic", targets: ["WorldTopMusic"])
    ],
    targets: [
        .executableTarget(
            name: "WorldTopMusic",
            path: "Sources/WorldTopMusic"
        )
    ]
)
