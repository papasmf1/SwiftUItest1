// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ProductApp",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "ProductApp",
            targets: ["ProductApp"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ccgus/fmdb.git", from: "2.7.7")
    ],
    targets: [
        .target(
            name: "ProductApp",
            dependencies: [
                .product(name: "FMDB", package: "fmdb")
            ]),
        .testTarget(
            name: "ProductAppTests",
            dependencies: ["ProductApp"]),
    ]
)

