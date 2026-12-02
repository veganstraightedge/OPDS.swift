// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "OPDS",
  platforms: [
    .macOS(.v27),
    .iOS(.v27),
  ],
  products: [
    .library(
      name: "OPDS",
      targets: ["OPDS"]
    )
  ],
  targets: [
    .target(
      name: "OPDS"
    ),
    .testTarget(
      name: "OPDSTests",
      dependencies: ["OPDS"],
      resources: [.copy("Fixtures")]
    ),
  ]
)
