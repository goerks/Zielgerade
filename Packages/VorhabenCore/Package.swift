// swift-tools-version: 5.10
// Plattformunabhängiger Kern der App «Vorhaben».
// Enthält Datenmodell, Logik und Speicherung – baut und testet auch unter Linux.
import PackageDescription

let package = Package(
    name: "VorhabenCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "VorhabenCore", targets: ["VorhabenCore"]),
    ],
    targets: [
        .target(name: "VorhabenCore"),
        .testTarget(name: "VorhabenCoreTests", dependencies: ["VorhabenCore"]),
    ]
)
