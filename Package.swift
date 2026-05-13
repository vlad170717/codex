// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TaskDecisionBook",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "TaskDecisionBook", targets: ["TaskDecisionApp"]),
        .library(name: "TaskDecisionCore", targets: ["TaskDecisionCore"])
    ],
    targets: [
        .target(name: "TaskDecisionCore"),
        .executableTarget(
            name: "TaskDecisionApp",
            dependencies: ["TaskDecisionCore"]
        ),
        .testTarget(
            name: "TaskDecisionCoreTests",
            dependencies: ["TaskDecisionCore"]
        )
    ]
)
