// swift-tools-version: 6.0
// Zielgerade – plattformunabhängiger Kern (Inkrement 1: UC-01 v1.0, UC-02 v1.0).
// Baut und testet im Linux-Container und auf macOS. Die SwiftUI-App (App/) bindet ihn ein.
import PackageDescription

let package = Package(
    name: "ZielgeradeKern",
    defaultLocalization: "de",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "ZielgeradeKern", targets: ["ZielgeradeKern"])],
    targets: [
        .target(name: "ZielgeradeKern"),
        .testTarget(
            name: "ZielgeradeKernTests",
            dependencies: ["ZielgeradeKern"],
            resources: [.copy("Formate")]
        ),
    ]
)
