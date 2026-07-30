// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "TimeWarriorCharts",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(
            name: "tw-charts",
            targets: ["TimeWarriorCharts"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/apple/swift-argument-parser",
            from: "1.2.2",
        ),
    ],
    targets: [
        .executableTarget(
            name: "TimeWarriorCharts",
            dependencies: [
                .product(
                    name: "ArgumentParser",
                    package: "swift-argument-parser",
                ),
            ],
        ),
        .testTarget(
            name: "TimeWarriorChartsTests",
            dependencies: ["TimeWarriorCharts"],
        ),
    ],
)
