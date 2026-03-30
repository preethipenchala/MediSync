// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "FeaturePlayer",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "FeaturePlayer", targets: ["FeaturePlayer"])
    ],
    dependencies: [
        .package(path: "../../SFPlayer"),
        .package(path: "../../SFData"),
        .package(path: "../../SFCore")
    ],
    targets: [
        .target(name: "FeaturePlayer", dependencies: ["SFPlayer", "SFData", "SFCore"], path: "Sources/FeaturePlayer")
    ]
)
