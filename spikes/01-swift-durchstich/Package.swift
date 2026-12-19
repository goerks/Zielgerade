// swift-tools-version: 5.10
// Spike 01 – Durchstich: Baut und testet ein plattformunabhängiges Swift-Paket im Linux-Container.
import PackageDescription

let package = Package(
    name: "DurchstichKern",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "DurchstichKern", targets: ["DurchstichKern"])],
    targets: [
        .target(name: "DurchstichKern"),
        .testTarget(name: "DurchstichKernTests", dependencies: ["DurchstichKern"]),
    ]
)
