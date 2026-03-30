// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "SFDesignSystem",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "SFDesignSystem", targets: ["SFDesignSystem"])
    ],
    dependencies: [
        .package(path: "../SFCore")
    ],
    targets: [
        .target(name: "SFDesignSystem", dependencies: ["SFCore"], path: "Sources/SFDesignSystem")
    ]
)
