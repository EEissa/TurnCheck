// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TurnCheck",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "TurnCheck", targets: ["TurnCheck"]),
        .executable(name: "turncheck", targets: ["CLI"])
    ],
    targets: [
        .target(name: "TurnCheck"),
        .executableTarget(name: "CLI", dependencies: ["TurnCheck"]),
        .testTarget(name: "TurnCheckTests", dependencies: ["TurnCheck"])
    ]
)
