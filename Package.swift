// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "PhoneFinder",
    platforms: [
        .macOS(.v12),
        .iOS(.v15),
    ],
    products: [
        .library(name: "PhoneFinder", targets: ["PhoneFinder"]),
    ],
    targets: [
        .target(name: "PhoneFinder"),
    ]
)
