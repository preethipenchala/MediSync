// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "SFData",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "SFData", targets: ["SFData"])
    ],
    dependencies: [
        .package(path: "../SFCore"),
        .package(path: "../SFDomain")
    ],
    targets: [
        .target(name: "SFData", dependencies: ["SFCore", "SFDomain"], path: "Sources/SFData")
    ]
)
