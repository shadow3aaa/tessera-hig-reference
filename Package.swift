// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TesseraHigReference",
    platforms: [
        .macOS("26.0"),
        .iOS("26.0"),
    ],
    products: [
        .library(
            name: "HigShowcase",
            targets: ["HigShowcase"]
        ),
        .executable(
            name: "HigMacCapture",
            targets: ["HigMacCapture"]
        ),
    ],
    targets: [
        .target(
            name: "HigShowcase",
            path: "Sources/HigShowcase",
            swiftLanguageModes: [.v5]
        ),
        .executableTarget(
            name: "HigMacCapture",
            dependencies: ["HigShowcase"],
            path: "Sources/HigMacCapture",
            swiftLanguageModes: [.v5]
        ),
    ]
)
