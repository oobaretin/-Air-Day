// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AirDayCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v13)
    ],
    products: [
        .library(name: "AirDayCore", targets: ["AirDayCore"])
    ],
    targets: [
        .target(name: "AirDayCore"),
        .testTarget(name: "AirDayCoreTests", dependencies: ["AirDayCore"])
    ]
)