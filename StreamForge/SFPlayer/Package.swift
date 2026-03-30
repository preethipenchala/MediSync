// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "SFPlayer",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "SFPlayer", targets: ["SFPlayer"])
    ],
    dependencies: [
        .package(path: "../SFCore"),
        .package(path: "../SFDesignSystem")
    ],
    targets: [
        .target(name: "SFPlayer", dependencies: ["SFCore", "SFDesignSystem"], path: "Sources/SFPlayer")
    ]
)
