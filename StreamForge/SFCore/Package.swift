// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "SFCore",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "SFCore", targets: ["SFCore"])
    ],
    targets: [
        .target(name: "SFCore", path: "Sources/SFCore")
    ]
)
