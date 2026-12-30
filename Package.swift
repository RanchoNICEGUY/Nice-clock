// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NiceClock",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "ClockApp", targets: ["ClockApp"])
    ],
    targets: [
        .executableTarget(
            name: "ClockApp",
            dependencies: [],
            path: "Sources/ClockApp"
        ),
        .testTarget(name: "ClockAppTests", dependencies: ["ClockApp"])
    ]
)
