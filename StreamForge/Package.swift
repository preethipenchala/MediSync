// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "StreamForgeWorkspace",
    platforms: [.iOS(.v16)],
    products: [
        // Export a single aggregate library that depends on package products via the StreamForgeRoot target
        .library(name: "StreamForge", type: .dynamic, targets: ["StreamForgeRoot"])
    ],
    dependencies: [
        .package(path: "./SFCore"),
        .package(path: "./SFDomain"),
        .package(path: "./SFData"),
        .package(path: "./SFDesignSystem"),
        .package(path: "./SFPlayer"),
        .package(path: "./Features/FeaturePlayer")
    ],
    targets: [
        .target(name: "StreamForgeRoot", dependencies: [
            .product(name: "SFCore", package: "SFCore"),
            .product(name: "SFDomain", package: "SFDomain"),
            .product(name: "SFData", package: "SFData"),
            .product(name: "SFDesignSystem", package: "SFDesignSystem"),
            .product(name: "SFPlayer", package: "SFPlayer"),
            .product(name: "FeaturePlayer", package: "FeaturePlayer")
        ])
    ]
)
