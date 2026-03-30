// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "SFDomain",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "SFDomain", targets: ["SFDomain"])
    ],
    targets: [
        .target(name: "SFDomain", path: "Sources/SFDomain")
    ]
)
