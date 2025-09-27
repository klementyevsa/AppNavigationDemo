// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "FlowStacksMultipleRoutes",
  platforms: [.iOS(.v15)],
  products: [
    .library(name: "FlowStacksMultipleRoutes", targets: ["FlowStacksMultipleRoutes"])
  ],
  dependencies: [
    .package(url: "https://github.com/johnpatrickmorgan/FlowStacks", from: "0.9.0")
  ],
  targets: [
    .target(
      name: "FlowStacksMultipleRoutes",
      dependencies: [
        .product(name: "FlowStacks", package: "flowstacks")
      ],
      path: "Sources/FlowStacksMultipleRoutes"
    )
  ]
)
